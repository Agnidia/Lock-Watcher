//
//  AuthenticationManager.swift
//
//  Created on 21.07.2024.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import LocalAuthentication

/// Authenticates the owner and remembers a success until the auto-lock timer resets it.
///
/// `@unchecked Sendable`: nothing synchronises `isUnlocked`, so calls must not overlap.
final class AuthenticationManager: @unchecked Sendable {
    private let securityUtil: SecurityUtilProtocol
    private let logger: LogProtocol
    
    private var isUnlocked = false
    private let autoLockInterval: TimeInterval = 900
    
    init(logger: LogProtocol, securityUtil: SecurityUtilProtocol) {
        self.logger = logger
        self.securityUtil = securityUtil
    }
    
    /// Uses the Local Authentication policy that `settings` selects, or the app password when none is
    /// selected or the user picks the fallback. Succeeds without a prompt when the app password is
    /// needed but none is saved.
    ///
    /// - Returns: `false` if the user cancels.
    /// - Throws: On a wrong password or a Local Authentication failure.
    func authenticate(with settings: AuthSettings) async throws -> Bool {
        if isUnlocked {
            return true
        }
        if let policy = localAuthPolicy(for: settings) {
            do {
                isUnlocked = try await authenticate(with: policy)
            } catch let error as LAError where error.code == .userFallback {
                isUnlocked = try await authenticateWithPassword()
            }
        } else {
            isUnlocked = try await authenticateWithPassword()
        }
        if isUnlocked {
            lockAfter(autoLockInterval)
        }
        return isUnlocked
    }
    
    /// Returns false if cancelled by user, and true without a prompt when no password is saved.
    private func authenticateWithPassword() async throws -> Bool {
        guard securityUtil.hasPassword() else {
            return true
        }
        
        return try await MainActor.run {
            let alert = NSAlert()
            alert.messageText = NSLocalizedString("EnterPassword", comment: "")
            alert.addButton(withTitle: NSLocalizedString("ButtonOk", comment: ""))
            alert.addButton(withTitle: NSLocalizedString("ButtonCancel", comment: ""))
            alert.alertStyle = .warning
            let inputTextField = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
            alert.accessoryView = inputTextField
            if alert.runModal() == .alertFirstButtonReturn {
                if securityUtil.isValid(password: inputTextField.stringValue) {
                    return true
                } else {
                    throw Failure.passwordAuthenticationFailed
                }
            } else {
                return false
            }
        }
    }
    
    /// Returns false if cancelled by user. `policy` only gates availability; the evaluation itself
    /// uses `.deviceOwnerAuthentication`.
    private func authenticate(with policy: LAPolicy) async throws -> Bool {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(policy, error: &error) else  {
            if let error {
                logger.error(String(describing: error))
                throw error
            } else {
                logger.error(String(describing: Failure.localAuthenticationFailed.description))
                throw Failure.localAuthenticationFailed
            }
        }
        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: authenticationReason) { success, authenticationError in
                if success {
                    continuation.resume(returning: true)
                } else if let error = authenticationError as? LAError, error.code == LAError.userCancel {
                    continuation.resume(returning: false)
                } else {
                    continuation.resume(throwing: authenticationError ?? Failure.localAuthenticationFailed)
                }
            }
        }
    }
    
    private func lockAfter(_ interval: TimeInterval) {
        Timer.scheduledTimer(withTimeInterval: autoLockInterval, repeats: false, block: resetUnlock)
    }
    
    @Sendable
    private func resetUnlock(_ timer: Timer) {
        isUnlocked = false
    }
    
    private var authenticationReason: String {
        NSLocalizedString("AuthInfo", comment: "")
    }
    
    /// `nil` means the app password is the only factor.
    private func localAuthPolicy(for settings: AuthSettings) -> LAPolicy? {
        if settings.devicePassword {
            .deviceOwnerAuthentication
        } else {
            if settings.biometrics, settings.watch {
                LAPolicy.deviceOwnerAuthenticationWithBiometricsOrCompanion
            } else if settings.biometrics {
                LAPolicy.deviceOwnerAuthenticationWithBiometrics
            } else if settings.watch {
                LAPolicy.deviceOwnerAuthenticationWithCompanion
            } else {
                nil
            }
        }
    }
}

extension AuthenticationManager {
    /// Authentication failures raised by this class; `description` is localized.
    enum Failure: Error, CustomStringConvertible {
        case localAuthenticationFailed
        case passwordAuthenticationFailed
        
        var description: String {
            switch self {
            case .localAuthenticationFailed:
                NSLocalizedString("Auth_deviceAuthenticationFailed", comment: "")
            case .passwordAuthenticationFailed:
                NSLocalizedString("Auth_passwordAuthenticationFailed", comment: "")
            }
        }
    }
}
