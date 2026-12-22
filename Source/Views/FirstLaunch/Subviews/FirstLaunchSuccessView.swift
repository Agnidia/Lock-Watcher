//
//  FirstLaunchSuccessView.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A SwiftUI view that presents a success message and visuals to the user when the initial setup completes successfully.
struct FirstLaunchSuccessView: View {
    let successCountDown: Int
    
    let frameSize: CGSize
    
    var body: some View {
        VStack {
            Label("SetupSuccess", systemImage: "bolt.circle")
                .font(.system(size: frameSize.height * 0.2))
                .padding(.horizontal)
                .foregroundColor(DesignSystem.Colors.success)
                .accessibilityLabel(AccessibilityLabel.FirstLaunch.success)
            
            Text("Tips0")
                .font(DesignSystem.Typography.headline)
                .foregroundColor(DesignSystem.Colors.success)
            
            Image("tips0").aspectRatio(contentMode: .fit)
                .frame(width: frameSize.width, alignment: .center)
                .accessibilityHidden(true)
            
            Text(PluralLocalization.string("SuccessTimer %d", count: successCountDown))
                .font(DesignSystem.Typography.body)
                .accessibilityIdentifier(AccessibilityID.FirstLaunch.successCountdown)
                .accessibilityLabel(AccessibilityLabel.FirstLaunch.countdown(successCountDown))
        }
    }
}

#if DEBUG
    #Preview("Success View") {
        FirstLaunchSuccessView(successCountDown: 5, frameSize: CGSize(width: 400, height: 300))
    }
#endif

// MARK: - Test Info

// @test-file: Tests/Utils/PluralLocalizationTests.swift
// @test-coverage: Visible countdown uses the same count as its VoiceOver label.
