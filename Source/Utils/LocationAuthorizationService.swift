//
//  LocationAuthorizationService.swift
//
//  Created on 13.10.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import CoreLocation

/// Location permission state, requests and change observation.
@MainActor
protocol LocationAuthorizationProviding: AnyObject {
    /// Read live on each access.
    var authorizationStatus: CLAuthorizationStatus { get }
    /// True while a requested permission is still undetermined.
    var isRequestPending: Bool { get }
    /// Completes with `true` only for `.authorizedAlways`, at once when the status is already
    /// determined. Requests made while it is not share one prompt.
    func requestAuthorization(completion: @escaping @MainActor (Bool) -> Void)
    /// `handler` runs on every report and refresh, even without a change, while the caller retains the
    /// returned observation.
    func observeAuthorization(_ handler: @escaping @MainActor (CLAuthorizationStatus) -> Void) -> LocationAuthorizationObservation
    /// Delivers the current status to observers and settles pending requests if it is determined.
    func refreshAuthorization()
}

/// A registration for status changes. The service holds it weakly, so the caller must retain it.
@MainActor
final class LocationAuthorizationObservation {
    private var handler: (@MainActor (CLAuthorizationStatus) -> Void)?
    
    init(handler: @escaping @MainActor (CLAuthorizationStatus) -> Void) {
        self.handler = handler
    }
    
    /// Stops further calls to the handler.
    func cancel() {
        handler = nil
    }
    
    func notify(_ status: CLAuthorizationStatus) {
        handler?(status)
    }
}

/// Asks for when-in-use authorization, reports `.authorizedAlways` as granted, and re-reads the
/// status whenever the app becomes active.
@MainActor
final class LocationAuthorizationService: NSObject, LocationAuthorizationProviding {
    private let manager: CLLocationManager?
    private let currentStatus: @MainActor () -> CLAuthorizationStatus
    private let requestPermission: @MainActor () -> Void
    private var pendingCompletions: [@MainActor (Bool) -> Void] = []
    private var observations: [WeakObservation] = []
    
    var authorizationStatus: CLAuthorizationStatus {
        currentStatus()
    }
    
    var isRequestPending: Bool {
        !pendingCompletions.isEmpty
    }
    
    override convenience init() {
        let manager = CLLocationManager()
        self.init(manager: manager, status: { manager.authorizationStatus }, request: { manager.requestWhenInUseAuthorization() })
    }
    
    private init(manager: CLLocationManager?, status: @escaping @MainActor () -> CLAuthorizationStatus, request: @escaping @MainActor () -> Void) {
        self.manager = manager
        currentStatus = status
        requestPermission = request
        super.init()
        manager?.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidBecomeActive), name: NSApplication.didBecomeActiveNotification, object: nil)
    }
    
    /// Runs on the given closures instead of a `CLLocationManager`.
    convenience init(status: @escaping @MainActor () -> CLAuthorizationStatus, request: @escaping @MainActor () -> Void) {
        self.init(manager: nil, status: status, request: request)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func requestAuthorization(completion: @escaping @MainActor (Bool) -> Void) {
        switch authorizationStatus {
        case .authorizedAlways:
            completion(true)
        case .notDetermined:
            let shouldRequest = pendingCompletions.isEmpty
            pendingCompletions.append(completion)
            if shouldRequest {
                requestPermission()
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
    
    func observeAuthorization(_ handler: @escaping @MainActor (CLAuthorizationStatus) -> Void) -> LocationAuthorizationObservation {
        let observation = LocationAuthorizationObservation(handler: handler)
        observations.removeAll { $0.value == nil }
        observations.append(WeakObservation(value: observation))
        return observation
    }
    
    func refreshAuthorization() {
        authorizationDidChange()
    }
    
    func authorizationDidChange() {
        let status = authorizationStatus
        observations.removeAll { $0.value == nil }
        for observation in observations {
            observation.value?.notify(status)
        }
        
        guard status != .notDetermined, !pendingCompletions.isEmpty else { return }
        let completions = pendingCompletions
        pendingCompletions.removeAll()
        for completion in completions {
            completion(status == .authorizedAlways)
        }
    }
    
    @objc
    private func applicationDidBecomeActive() {
        refreshAuthorization()
    }
}

extension LocationAuthorizationService: @MainActor CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationDidChange()
    }
}

@MainActor
private final class WeakObservation {
    weak var value: LocationAuthorizationObservation?
    
    init(value: LocationAuthorizationObservation) {
        self.value = value
    }
}

// MARK: - Test Info

// @test-file: Tests/ViewModels/SettingsViewModelTests.swift
