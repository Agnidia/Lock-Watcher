//
//  GeofenceListener.swift
//
//  Created on 08.10.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Combine
import CoreLocation
import Foundation

/// A source of location fixes and authorization updates.
@MainActor
protocol LocationMonitoring: AnyObject {
    /// Read live from Core Location.
    var authorizationStatus: CLAuthorizationStatus { get }
    /// Receives the newest location of each update.
    var onFix: ((CLLocation) -> Void)? { get set }
    /// Receives the status each time Core Location reports an authorization change.
    var onAuthorizationChange: ((CLAuthorizationStatus) -> Void)? { get set }
    
    /// Begins delivering fixes through `onFix`.
    func startUpdates()
    /// Ends the delivery begun by `startUpdates()`.
    func stopUpdates()
    
    /// Asks for a new fix while updates run; the result arrives through `onFix` and can be a cached one.
    func requestFix()
}

/// `LocationMonitoring` over a private `CLLocationManager`, so the geofence never shares the
/// snapshot location manager's delegate or monitoring state.
@MainActor
final class StandardLocationMonitor: NSObject, LocationMonitoring {
    private let manager = CLLocationManager()
    private let logger: LogProtocol
    
    var onFix: ((CLLocation) -> Void)?
    var onAuthorizationChange: ((CLAuthorizationStatus) -> Void)?
    
    init(logger: LogProtocol = Log(category: .geofenceListener)) {
        self.logger = logger
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        // A filter measures from the last delivered fix, not from the baseline, so it could hide a move.
        manager.distanceFilter = kCLDistanceFilterNone
        manager.pausesLocationUpdatesAutomatically = false
    }
    
    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }
    
    func startUpdates() {
        manager.startUpdatingLocation()
    }
    
    func stopUpdates() {
        manager.stopUpdatingLocation()
    }
    
    /// Restarts the updates, because `requestLocation()` cannot run together with `startUpdatingLocation()`.
    func requestFix() {
        manager.stopUpdatingLocation()
        manager.startUpdatingLocation()
    }
}

extension StandardLocationMonitor: @MainActor CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last else { return }
        onFix?(fix)
    }
    
    /// Only the error code is logged.
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        logger.error("Geofence location update failed: code \((error as NSError).code)")
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        onAuthorizationChange?(manager.authorizationStatus)
    }
}

/// Fix quality and distance rules for the geofence trigger.
enum GeofenceRule {
    /// Coarsest accepted accuracy radius, in meters. Independent of the threshold, because a limit as low
    /// as a short threshold would reject most Wi-Fi fixes and silence the trigger.
    static let maxHorizontalAccuracy: CLLocationAccuracy = 100
    
    /// Keeps a cached fix from an earlier day from becoming the baseline.
    static let maxFixAge: TimeInterval = 120
    
    /// Seconds before the lock whose fixes are averaged into the baseline.
    static let baselineWindow: TimeInterval = 60
    
    /// Rejects an invalid or too coarse accuracy, and a timestamp too far from `now` in either direction.
    static func isUsable(_ fix: CLLocation, now: Date) -> Bool {
        fix.horizontalAccuracy >= .zero
            && fix.horizontalAccuracy <= maxHorizontalAccuracy
            && abs(fix.timestamp.timeIntervalSince(now)) <= maxFixAge
    }
    
    /// Compares the raw distance: accuracy is not subtracted, so a short threshold can pass on jitter alone.
    static func hasMoved(from baseline: CLLocation, to fix: CLLocation, threshold: CLLocationDistance) -> Bool {
        fix.distance(from: baseline) >= threshold
    }
    
    /// Averages the fixes of the last `baselineWindow` seconds, weighted by accuracy; falls back to the
    /// newest fix when the window is empty.
    /// - Parameter fixes: Usable fixes, oldest first.
    static func baseline(from fixes: [CLLocation], now: Date) -> CLLocation? {
        guard let newest = fixes.last else { return nil }
        let recent = fixes.filter { now.timeIntervalSince($0.timestamp) <= baselineWindow }
        guard recent.count > 1 else { return newest }
        
        var latitude = 0.0
        var longitudeOffset = 0.0
        var totalWeight = 0.0
        for fix in recent {
            let weight = 1 / pow(max(fix.horizontalAccuracy, 1), 2)
            latitude += fix.coordinate.latitude * weight
            // Offsets from one fix keep the average correct across the 180° meridian.
            longitudeOffset += (fix.coordinate.longitude - newest.coordinate.longitude).remainder(dividingBy: 360) * weight
            totalWeight += weight
        }
        let longitude = (newest.coordinate.longitude + longitudeOffset / totalWeight).remainder(dividingBy: 360)
        return CLLocation(latitude: latitude / totalWeight, longitude: longitude)
    }
}

/// Emits `.locationChanged` once per lock period when two fixes in a row, received while locked, are at
/// least `threshold` from the position before the lock.
///
/// `isRunning` is `true` only while location updates are active: without location
/// authorization the stream stays open and monitoring starts when authorization arrives.
final class GeofenceListener: BaseListenerProtocol {
    // MARK: - Dependency injection
    
    private let logger: LogProtocol
    private let lockDetector: MacOSLockDetectorProtocol
    private let monitor: LocationMonitoring
    private let now: @MainActor () -> Date
    /// Meters from the baseline that count as moved.
    let threshold: CLLocationDistance
    
    // MARK: - Variables
    
    private(set) var isRunning: Bool = false
    
    private var continuation: AsyncStream<ListenerEvent>.Continuation?
    private var cancellables: Set<AnyCancellable> = .init()
    private var gate = LockGraceGate(grace: .zero)
    /// Usable fixes received while unlocked, oldest first.
    private var unlockedFixes: [CLLocation] = []
    /// Set when the lock begins; `nil` while unlocked.
    private var baseline: CLLocation?
    /// First locked fix past the threshold, waiting for a later fix to confirm it.
    private var candidate: CLLocation?
    
    /// Lets a late `onTermination` from a replaced stream skip the newer stream's state.
    private var generation = 0
    
    // MARK: - Initializer
    
    init(logger: LogProtocol = Log(category: .geofenceListener),
         lockDetector: MacOSLockDetectorProtocol,
         monitor: LocationMonitoring = StandardLocationMonitor(),
         now: @escaping @MainActor () -> Date = Date.init,
         threshold: CLLocationDistance)
    {
        self.logger = logger
        self.lockDetector = lockDetector
        self.monitor = monitor
        self.now = now
        self.threshold = threshold
    }
    
    // MARK: - Public Methods
    
    func start() -> AsyncStream<ListenerEvent> {
        logger.debug("GeofenceListener Started")
        teardown()
        generation += 1
        let streamGeneration = generation
        
        return AsyncStream { continuation in
            self.continuation = continuation
            
            self.monitor.onFix = { [weak self] fix in
                self?.handleFix(fix)
            }
            self.monitor.onAuthorizationChange = { [weak self] status in
                self?.applyAuthorization(status)
            }
            self.lockDetector.isLockedPublisher
                .sink { [weak self] isLocked in
                    self?.handleTick(isLocked: isLocked)
                }
                .store(in: &self.cancellables)
            
            self.applyAuthorization(self.monitor.authorizationStatus)
            
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor in
                    self?.cleanup(generation: streamGeneration)
                }
            }
        }
    }
    
    func stop() {
        logger.debug("GeofenceListener Stopped")
        teardown()
    }
    
    // MARK: - Private Methods
    
    private func teardown() {
        let open = continuation
        continuation = nil
        open?.finish()
        reset()
    }
    
    private func cleanup(generation streamGeneration: Int) {
        guard streamGeneration == generation else { return }
        continuation = nil
        reset()
    }
    
    private func reset() {
        if isRunning {
            monitor.stopUpdates()
        }
        isRunning = false
        monitor.onFix = nil
        monitor.onAuthorizationChange = nil
        cancellables.removeAll()
        gate = LockGraceGate(grace: .zero)
        clearPositions()
    }
    
    private func clearPositions() {
        unlockedFixes.removeAll()
        baseline = nil
        candidate = nil
    }
    
    /// `.authorizedAlways` is the only granted state on macOS; `.authorizedWhenInUse` is unavailable there.
    private func applyAuthorization(_ status: CLAuthorizationStatus) {
        guard continuation != nil else { return }
        
        guard status == .authorizedAlways else {
            if isRunning {
                monitor.stopUpdates()
                isRunning = false
            }
            logger.info("Geofence monitoring off: \(Self.reason(for: status))")
            return
        }
        
        guard !isRunning else { return }
        monitor.startUpdates()
        isRunning = true
        logger.info("Geofence monitoring on")
    }
    
    private func handleTick(isLocked: Bool) {
        let date = now()
        switch gate.tick(isLocked: isLocked, now: date) {
        case .didLock:
            baseline = GeofenceRule.baseline(from: unlockedFixes, now: date)
        case .didUnlock:
            // A failed post-unlock fix must leave no baseline from an earlier place.
            clearPositions()
            if isRunning {
                monitor.requestFix()
            }
        case .none, .fire:
            return
        }
    }
    
    /// While unlocked a usable fix feeds the next baseline. While locked it is only compared, so the
    /// baseline cannot drift along with a moving Mac.
    private func handleFix(_ fix: CLLocation) {
        guard isRunning, GeofenceRule.isUsable(fix, now: now()) else { return }
        
        switch gate.lockState {
        case .unknown:
            return
        case .unlocked:
            unlockedFixes.removeAll { fix.timestamp.timeIntervalSince($0.timestamp) > GeofenceRule.baselineWindow }
            unlockedFixes.append(fix)
        case .locked:
            compare(fix)
        }
    }
    
    /// Fires only when a later fix confirms the first one past the threshold, because one outlier is common.
    private func compare(_ fix: CLLocation) {
        guard let baseline else { return }
        guard GeofenceRule.hasMoved(from: baseline, to: fix, threshold: threshold) else {
            candidate = nil
            return
        }
        guard let candidate else {
            candidate = fix
            monitor.requestFix()
            return
        }
        // The restarted updates can deliver the candidate again from the cache.
        guard fix.timestamp > candidate.timestamp, gate.fireNow() else { return }
        logger.info("Location changed while locked")
        continuation?.yield((.onGeofenceListener, .locationChanged))
    }
    
    private static func reason(for status: CLAuthorizationStatus) -> String {
        switch status {
        case .notDetermined: "authorization not determined"
        case .restricted: "authorization restricted"
        case .denied: "authorization denied"
        case .authorizedAlways: "authorized"
        @unknown default: "authorization status \(status.rawValue)"
        }
    }
}

// MARK: - Test Info

// @test-file: Tests/Listeners/GeofenceListenerTests.swift
