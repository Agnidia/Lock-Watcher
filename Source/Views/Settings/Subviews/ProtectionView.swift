//
//  ProtectionView.swift
//
//  Created on 23.08.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A view component that provides a user interface for enabling protection access to the application.
/// The user can toggle the protection on or off and set a password to protect the access.
/// Allowing biometry replaces the password, so the password field and its button are disabled.
struct ProtectionView: View {
    @Binding var isProtectionEnable: Bool
    
    @Binding var authSettings: AuthSettings
    
    @State var password: String = ""
    
    var securityUtil: SecurityUtilProtocol
    
    /// Three form rows: the protection toggle, the password field with its Set button, and the biometry toggle.
    var body: some View {
        Toggle(isOn: $isProtectionEnable) {
            Text("ProtectAccess")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.protectionToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.protectAccess)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        
        LabeledContent("ProtectPassword") {
            HStack(spacing: DesignSystem.Spacing.sm) {
                SecureField("ProtectPassword", text: $password)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 200)
                    .disabled(isProtectionEnable == false || authSettings == .biometricsOrWatch)
                    .accessibilityIdentifier(AccessibilityID.Settings.passwordField)
                    .accessibilityHint(AccessibilityHint.Settings.passwordHint)
                
                Button("ButtonSet") {
                    Task { [securityUtil, psw = password] in
                        await securityUtil.save(password: psw)
                    }
                    password = "" // Clear the password field after saving.
                }
                .disabled(isProtectionEnable == false || password.isEmpty || authSettings == .biometricsOrWatch)
                .accessibilityIdentifier(AccessibilityID.Settings.setPasswordButton)
                .accessibilityLabel(AccessibilityLabel.Settings.setPassword)
            }
        }
        
        Toggle(isOn: biometryToggle) {
            Text("BiometryAllowed")
        }
        .disabled(!isProtectionEnable)
        .accessibilityIdentifier(AccessibilityID.Settings.biometryToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.biometryAllowed)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
    
    private var biometryToggle: Binding<Bool> {
        .init(
            get: {
                authSettings == .biometricsOrWatch
            },
            set: { isOn in
                authSettings = isOn ? .biometricsOrWatch : .empty
            }
        )
    }
}

#if DEBUG
    #Preview("Protection Enabled") {
        ProtectionView(isProtectionEnable: .constant(true), authSettings: .constant(.biometricsOrWatch), securityUtil: SecurityUtil.preview)
    }
    
    #Preview("Protection Disabled") {
        ProtectionView(isProtectionEnable: .constant(false), authSettings: .constant(.biometricsOrWatch), securityUtil: SecurityUtil.preview)
    }
#endif
