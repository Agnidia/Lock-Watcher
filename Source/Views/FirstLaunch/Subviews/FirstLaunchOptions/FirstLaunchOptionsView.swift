//
//  FirstLaunchOptionsView.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// The first-launch subset of the settings toggles; each change is saved at once.
@MainActor
struct FirstLaunchOptionsView: View {
    @Environment(FirstLaunchOptionsViewModel.self) var viewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.lg) {
            LaunchAtLoginView()
            UseSnapshotOnWakeUpView(isUseSnapshotOnWakeUp: viewModel.isUseSnapshotOnWakeUp)
            UseSnapshotOnLoginView(isUseSnapshotOnLogin: viewModel.isUseSnapshotOnLogin)
            AddLocationToSnapshotView(addLocationToSnapshot: viewModel.addLocationToSnapshot, requestAuthorization: viewModel.requestSnapshotLocationAuthorization)
            ICloudSyncView(isICloudSyncEnable: viewModel.isICloudSyncEnable)
            
            Divider()
        }
        .accessibilityIdentifier(AccessibilityID.FirstLaunch.optionsContainer)
    }
}

#if DEBUG
    #Preview("Options View") {
        FirstLaunchOptionsView()
            .environment(FirstLaunchOptionsViewModel.preview)
    }
#endif

// MARK: - Test Info

// @test-file: Tests/ViewModels/FirstLaunchViewModelTests.swift
