//
//  InfoViews.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A SwiftUI view that displays informational controls and links for the application.
struct InfoView: View {
    @Environment(InfoViewModel.self) var viewModel: InfoViewModel
    
    /// Expansion state local to this view; the initializer value is only the starting state.
    @State var isInfoExtended = true
    
    var body: some View {
        let _ = Self.logViewChanges()
        VStack(alignment: .leading) {
            VStack(alignment: .center) {
                if AppSettings.isImageCaptureDebug {
                    Button(action: viewModel.debugTrigger, label: viewModel.debugTitle)
                        .accessibilityIdentifier(AccessibilityID.Info.debugTriggerButton)
                    
                    Button(action: viewModel.cleanAll, label: viewModel.cleanTitle)
                        .accessibilityIdentifier(AccessibilityID.Info.cleanButton)
                }
                
                Link(destination: viewModel.companionUrl, label: viewModel.companionTitle)
                    .accessibilityIdentifier(AccessibilityID.Info.companionButton)
                    .accessibilityLabel(AccessibilityLabel.Info.openCompanion)
                    .accessibilityHint(AccessibilityHint.Info.openCompanion)
                
                SettingsLink(label: viewModel.openSettingsTitle)
                    .accessibilityIdentifier(AccessibilityID.Info.openSettingsButton)
                    .accessibilityLabel(AccessibilityLabel.Info.openSettings)
                
                Button(action: viewModel.quitApp, label: viewModel.quitAppTitle)
                    .accessibilityIdentifier(AccessibilityID.Info.quitButton)
                    .accessibilityLabel(AccessibilityLabel.Info.quitApp)
                
                Link(viewModel.linkText, destination: viewModel.linkUrl)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier(AccessibilityID.Info.websiteLink)
                    .accessibilityLabel(AccessibilityLabel.Info.visitWebsite)
            }
            .extended($isInfoExtended, font: DesignSystem.Typography.title)
        }
        .accessibilityIdentifier(AccessibilityID.Info.container)
    }
}

#if DEBUG
    #Preview("Info Collapsed") {
        InfoView(isInfoExtended: false).environment(InfoViewModel(thiefManager: ThiefManagerPreview()))
    }
    
    #Preview("Info Extended") {
        InfoView(isInfoExtended: true).environment(InfoViewModel(thiefManager: ThiefManagerPreview()))
    }
#endif
