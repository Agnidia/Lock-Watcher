//
//  SecurityAlertView.swift
//
//  Created on 02.02.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import SwiftUI

/// Represents a view for obtaining secure input, typically a password.
///
/// The user has the option to either confirm or cancel the action.
/// When either of the buttons is pressed, the alert view is dismissed.
/// Known gap: both buttons only dismiss, so the caller cannot tell confirm from cancel.
struct SecurityAlertView: View {
    @Binding var password: String
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack {
            Text("EnterPassword")
                .font(DesignSystem.Typography.headline)
                .padding()
                .accessibilityIdentifier(AccessibilityID.SecurityAlert.passwordPrompt)
                .accessibilityLabel(AccessibilityLabel.SecurityAlert.enterPassword)
            
            SecureField("", text: $password)
                .textFieldStyle(.roundedBorder)
                .padding()
                .accessibilityIdentifier(AccessibilityID.SecurityAlert.passwordField)
                .accessibilityLabel(AccessibilityLabel.SecurityAlert.passwordField)
            
            Divider()
            
            HStack {
                Spacer()
                
                Button(action: {
                    isPresented = false
                }) {
                    Text("ButtonOk")
                }
                .accessibilityIdentifier(AccessibilityID.SecurityAlert.okButton)
                .accessibilityLabel(AccessibilityLabel.SecurityAlert.confirm)
                
                Spacer()
                
                Divider()
                
                Spacer()
                
                Button(action: {
                    isPresented = false
                }) {
                    Text("ButtonCancel")
                }
                .accessibilityIdentifier(AccessibilityID.SecurityAlert.cancelButton)
                .accessibilityLabel(AccessibilityLabel.SecurityAlert.cancel)
                
                Spacer()
            }
            .padding(.zero)
        }
        .background(DesignSystem.Colors.alertBackground)
        .accessibilityIdentifier(AccessibilityID.SecurityAlert.container)
    }
}

#if DEBUG
    #Preview("Security Alert") {
        SecurityAlertView(password: .constant("1234"), isPresented: .constant(true))
    }
#endif
