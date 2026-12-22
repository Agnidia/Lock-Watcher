//
//  PushRegistrationModel.swift
//
//  Created on 11.11.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation
import Observation

/// The APNs topic and environment this build pairs with.
struct CompanionConfiguration: Sendable, Equatable {
    let topic: String
    let environment: APNsEnvironment
    
    /// The environment comes from the `APS_ENVIRONMENT` build setting that also feeds the `aps-environment` entitlement, never from `#if DEBUG`.
    /// Any value but `production` selects the sandbox.
    static func main() -> CompanionConfiguration {
        let environment = Bundle.main.object(forInfoDictionaryKey: "LWAPSEnvironment") as? String
        return CompanionConfiguration(topic: Bundle.main.bundleIdentifier ?? "", environment: environment == "production" ? .production : .sandbox)
    }
}

/// The system side of pairing. The token or the failure reaches ``PushRegistrationModel`` later, not as a result of these calls.
protocol RemoteNotificationRegistering: Sendable {
    /// True when notifications are allowed; it can stay suspended while the system prompt is on screen.
    func requestAuthorization() async -> Bool
    /// Starts APNs registration without waiting for the token.
    @MainActor
    func registerForRemoteNotifications()
}

/// Answers with a fixed permission and never delivers a token, for previews, screenshots and tests.
struct StubRemoteNotificationRegistrar: RemoteNotificationRegistering {
    let isAuthorized: Bool
    
    func requestAuthorization() async -> Bool {
        isAuthorized
    }
    
    @MainActor
    func registerForRemoteNotifications() {}
}

/// Turns notification permission and the APNs device token into a pairing code; the token lives in memory only, because APNs may rotate it.
@MainActor
@Observable
final class PushRegistrationModel {
    /// What the Pair tab shows; only `ready` has a code to scan.
    enum State: Equatable {
        case needsAuthorization
        case denied
        case registering
        case ready(PairingPayload)
        case failed
    }
    
    private(set) var state: State = .needsAuthorization
    
    @ObservationIgnored private let registrar: any RemoteNotificationRegistering
    @ObservationIgnored private let configuration: CompanionConfiguration
    
    init(registrar: any RemoteNotificationRegistering, configuration: CompanionConfiguration) {
        self.registrar = registrar
        self.configuration = configuration
    }
    
    /// Asks for permission, then registers. A code already shown stays while APNs is asked again.
    func start() async {
        guard await registrar.requestAuthorization() else {
            state = .denied
            return
        }
        if case .ready = state {
            registrar.registerForRemoteNotifications()
            return
        }
        state = .registering
        registrar.registerForRemoteNotifications()
    }
    
    /// A token or topic that fails the pairing rules ends in ``State/failed``.
    func didRegister(deviceToken: Data) {
        let hex = deviceToken.map { String(format: "%02x", $0) }.joined()
        if let payload = try? PairingPayload(token: hex, environment: configuration.environment, topic: configuration.topic) {
            state = .ready(payload)
        } else {
            state = .failed
        }
    }
    
    /// Also replaces a code that is already shown.
    func didFailToRegister() {
        state = .failed
    }
}

// MARK: - Test Info

// @test-file: CompanionTests/CompanionCoreTests.swift
