//
//  TriggerManager.swift
//
//  Created on 06.01.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import CoreLocation
import Foundation

typealias MainActorTriggerClosure = @MainActor (TriggerType) -> Void

/// Defines a protocol for trigger management.
///
/// - Important: All trigger managers are `@MainActor` isolated because they
///   interact with `@MainActor` listeners and UI callbacks.
@MainActor
protocol TriggerManagerProtocol: Sendable {
    /// Starts the enabled listeners and stops the disabled ones, so it also applies changed settings.
    /// `triggerBlock` receives every event except `.onACPower`.
    func start(settings: AppSettingsProtocol?, triggerBlock: @escaping MainActorTriggerClosure)
    
    /// Stops all running triggers.
    func stop()
}

/// Builds the listener for a name, or `nil` when the build does not ship it.
typealias ListenerFactory = @MainActor (ListenerName, MacOSLockDetectorProtocol, TriggerSettings) -> BaseListenerProtocol?

/// Manages trigger listeners and coordinates event dispatching.
///
/// This class is `@MainActor` isolated because it manages `@MainActor` listeners
/// and dispatches callbacks to the main thread.
@MainActor
final class TriggerManager: TriggerManagerProtocol {
    // MARK: - Dependency injection
    
    private var settings: AppSettingsProtocol?
    
    private let logger: LogProtocol
    
    private var triggerBlock: MainActorTriggerClosure?
    
    private let lockDetector: MacOSLockDetectorProtocol
    
    private let makeListener: ListenerFactory
    
    private let locationAuthorization: LocationAuthorizationProviding
    private var authorizationObservation: LocationAuthorizationObservation?
    private var isWatching = false
    
    private var listenerTasks: [ListenerName: Task<Void, Never>] = [:]
    
    /// The setting value each current listener was built with, for the listeners that take one.
    private var tuningInUse: [ListenerName: Int] = [:]
    
    private var currentTriggers: TriggerSettings {
        settings?.triggers ?? TriggerSettings()
    }
    
    /// One listener per name the build ships.
    private lazy var listeners: [ListenerName: BaseListenerProtocol] = Dictionary(
        uniqueKeysWithValues: ListenerName.allCases.compactMap { name in
            buildListener(name).map { (name, $0) }
        }
    )
    
    init(logger: LogProtocol = Log(category: .triggerManager),
         lockDetector: MacOSLockDetectorProtocol = MacOSLockDetector(),
         locationAuthorization: LocationAuthorizationProviding = LocationAuthorizationService(),
         makeListener: @escaping ListenerFactory = TriggerManager.defaultListener)
    {
        self.logger = logger
        self.lockDetector = lockDetector
        self.locationAuthorization = locationAuthorization
        self.makeListener = makeListener
        authorizationObservation = locationAuthorization.observeAuthorization { [weak self] status in
            self?.reconcileGeofence(status: status)
        }
    }
    
    static func defaultListener(_ name: ListenerName, _ lockDetector: MacOSLockDetectorProtocol, _ triggers: TriggerSettings) -> BaseListenerProtocol? {
        switch name {
        case .onWakeUpListener: WakeUpListener()
        case .onWrongPassword: AppSettings.isMASBuild ? nil : WrongPasswordListener()
        case .onBatteryPowerListener: PowerListener()
        case .onUSBConnectionListener: USBListener()
        case .onLoginListener: LoginListener(lockDetector: lockDetector)
        case .onDisplayListener: DisplayListener(lockDetector: lockDetector)
        case .onGeofenceListener: GeofenceListener(lockDetector: lockDetector, threshold: CLLocationDistance(triggers.locationChangeDistance))
        case .onLockedInputListener: LockedInputListener(lockDetector: lockDetector, grace: TimeInterval(triggers.lockedInputDelay))
        }
    }
    
    // MARK: - public
    
    /// Also rebuilds a listener whose tuning value changed. The geofence is not started here:
    /// the authorization refresh reconciles it.
    func start(settings: AppSettingsProtocol?, triggerBlock: @escaping MainActorTriggerClosure = { _ in }) {
        logger.debug("Starting all triggers")
        
        self.settings = settings
        self.triggerBlock = triggerBlock
        isWatching = true
        
        // Must come first: the refresh starts the geofence synchronously, so a later rebuild would leave it stopped.
        applyChangedTuning()
        
        locationAuthorization.refreshAuthorization()
        
        startListener(.onWakeUpListener, enabled: settings?.triggers.isUseSnapshotOnWakeUp == true)
        startListener(.onWrongPassword, enabled: settings?.triggers.isUseSnapshotOnWrongPassword == true)
        startListener(.onBatteryPowerListener, enabled: settings?.triggers.isUseSnapshotOnSwitchToBatteryPower == true)
        startListener(.onUSBConnectionListener, enabled: settings?.triggers.isUseSnapshotOnUSBMount == true)
        startListener(.onLoginListener, enabled: settings?.triggers.isUseSnapshotOnLogin == true)
        startListener(.onDisplayListener, enabled: settings?.triggers.isUseSnapshotOnDisplayAttach == true)
        startListener(.onLockedInputListener, enabled: settings?.triggers.isUseSnapshotOnLockedInput == true)
    }
    
    func stop() {
        logger.debug("Stop all triggers")
        isWatching = false
        
        for (_, task) in listenerTasks {
            task.cancel()
        }
        listenerTasks.removeAll()
        
        for listener in listeners.values {
            listener.stop()
        }
    }
    
    // MARK: - private
    
    /// Runs the geofence only while watching with location authorization. Any other status also turns
    /// the stored setting off, except while the permission prompt is pending.
    private func reconcileGeofence(status: CLAuthorizationStatus) {
        guard let settings else {
            startListener(.onGeofenceListener, enabled: false)
            return
        }
        
        if status != .authorizedAlways, !(status == .notDetermined && locationAuthorization.isRequestPending), settings.triggers.isUseSnapshotOnLocationChange {
            var triggers = settings.triggers
            triggers.isUseSnapshotOnLocationChange = false
            self.settings?.triggers = triggers
        }
        
        startListener(.onGeofenceListener, enabled: isWatching && status == .authorizedAlways && settings.triggers.isUseSnapshotOnLocationChange)
    }
    
    /// A listener can hold an open stream while `isRunning` is false (geofence without
    /// authorization), so a disabled flag stops any listener that still has a task.
    private func startListener(_ name: ListenerName, enabled: Bool) {
        guard let listener = listeners[name] else { return }
        
        if enabled {
            guard !listener.isRunning else { return }
            
            let stream = listener.start()
            listenerTasks[name]?.cancel()
            listenerTasks[name] = Task { [weak self] in
                for await (listenerName, triggerType) in stream {
                    if triggerType != .onACPower {
                        self?.triggerBlock?(triggerType)
                    }
                    self?.listenerDidFire(listenerName)
                }
            }
        } else {
            let task = listenerTasks.removeValue(forKey: name)
            task?.cancel()
            if task != nil || listener.isRunning {
                listener.stop()
            }
        }
    }
    
    /// A fresh instance stays unarmed until the next lock, which bounds most listeners to one fire per lock period;
    /// a listener that re-arms itself is kept, so its own state rules out a second fire for one input.
    private func listenerDidFire(_ name: ListenerName) {
        guard listeners[name]?.keepsRunningAfterEvent != true else { return }
        restartListener(type: name)
    }
    
    /// Replaces a listener with a fresh instance after it yields.
    private func restartListener(type: ListenerName) {
        listenerTasks[type]?.cancel()
        listenerTasks[type] = nil
        listeners[type]?.stop()
        
        listeners[type] = buildListener(type)
        let geofenceAllowed = type != .onGeofenceListener || (isWatching && locationAuthorization.authorizationStatus == .authorizedAlways && currentTriggers.isUseSnapshotOnLocationChange)
        startListener(type, enabled: geofenceAllowed)
    }
    
    private func buildListener(_ name: ListenerName) -> BaseListenerProtocol? {
        let triggers = currentTriggers
        tuningInUse[name] = Self.tuning(of: name, in: triggers)
        return makeListener(name, lockDetector, triggers)
    }
    
    private static func tuning(of name: ListenerName, in triggers: TriggerSettings) -> Int? {
        switch name {
        case .onLockedInputListener: triggers.lockedInputDelay
        case .onGeofenceListener: triggers.locationChangeDistance
        default: nil
        }
    }
    
    /// The value is fixed per listener instance, so a changed one replaces the listener; `startListener` then starts it if enabled.
    private func applyChangedTuning() {
        let triggers = currentTriggers
        for (name, inUse) in tuningInUse where inUse != Self.tuning(of: name, in: triggers) {
            listenerTasks.removeValue(forKey: name)?.cancel()
            listeners[name]?.stop()
            listeners[name] = buildListener(name)
        }
    }
}

// MARK: - Test Info

// @test-file: Tests/Managers/TriggerManagerTest.swift
// @related-tests: Tests/Listeners/GeofenceListenerTests.swift
