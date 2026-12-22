//
//  FirstLaunchFaultViews.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A SwiftUI view that presents a fault message and action to guide the user when there's a setup fault on first launch.
/// Its button opens Camera privacy and sets `isHidden`, which returns ``FirstLaunchView`` to the options step.
struct FirstLaunchFaultViews: View {
    @Binding var isHidden: Bool
    
    @State var frameSize: CGSize
    
    var body: some View {
        VStack {
            Label("SetupFault", systemImage: "exclamationmark.circle")
                .font(.system(size: frameSize.height * 0.25))
                .padding(.horizontal)
                .foregroundColor(DesignSystem.Colors.error)
                .accessibilityLabel(AccessibilityLabel.FirstLaunch.fault)
            
            Text("SetupFaultMessage")
                .font(DesignSystem.Typography.headline)
            
            Button("SetupOpenSettings") {
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!)
                isHidden = true
            }
            .accessibilityIdentifier(AccessibilityID.FirstLaunch.openSettingsButton)
            .accessibilityLabel(AccessibilityLabel.FirstLaunch.openCameraSettings)
        }
    }
}

#if DEBUG
    #Preview("Fault View") {
        FirstLaunchFaultViews(isHidden: .constant(false), frameSize: CGSize(width: 400, height: 300))
    }
#endif
