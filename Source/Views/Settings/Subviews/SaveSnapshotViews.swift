//
//  SaveSnapshotViews.swift
//
//  Created on 26.12.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import CameraSnap
import SwiftUI

/// A plural count label that reserves the width of its widest form in `range`, so the row does not shift.
@MainActor
struct StableCountLabel: View {
    let key: String
    let count: Int
    let range: ClosedRange<Int>
    var bundle: Bundle = .main
    
    var body: some View {
        ZStack(alignment: .leading) {
            ForEach(Array(range), id: \.self) { candidate in
                Text(PluralLocalization.string(key, count: candidate, bundle: bundle))
                    .hidden()
                    .accessibilityHidden(true)
            }
            Text(PluralLocalization.string(key, count: count, bundle: bundle))
        }
    }
}

/// A view component that allows the user to determine the number of last actions to keep.
@MainActor
struct KeepLastCountView: View {
    @Binding var keepLastActionsCount: Int
    
    var body: some View {
        Stepper(value: $keepLastActionsCount, in: 1 ... 30) {
            StableCountLabel(key: "KeepLastN %d", count: keepLastActionsCount, range: 1 ... 30)
        }
        .accessibilityIdentifier(AccessibilityID.Settings.keepLastStepper)
        .accessibilityLabel(AccessibilityLabel.Settings.keepLast(keepLastActionsCount))
    }
}

/// A view component that allows the user to toggle whether to send notifications via email,
/// and to specify the recipient email.
struct SendNotificationToMailView: View {
    @Binding var isSendNotificationToMail: Bool
    @Binding var mailRecipient: String
    
    var body: some View {
        Toggle(isOn: $isSendNotificationToMail) {
            Text("SendToMail")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.emailToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.sendEmail)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        
        LabeledContent("SettingsMailRecipient") {
            TextField("SettingsMailRecipient", text: $mailRecipient, prompt: Text("user@example.com"))
                .labelsHidden()
                .multilineTextAlignment(.trailing)
        }
        .disabled(isSendNotificationToMail == false)
        .accessibilityIdentifier(AccessibilityID.Settings.emailField)
    }
}

/// A view component that allows the user to toggle whether to add location information to the snapshot.
/// Turning it on requests location access; after a refusal, either alert button turns it off again.
@MainActor
struct AddLocationToSnapshotView: View {
    @Binding var addLocationToSnapshot: Bool
    let requestAuthorization: @MainActor (@escaping @MainActor (Bool) -> Void) -> Void
    
    @State private var showingAlert = false
    
    var body: some View {
        Toggle(isOn: $addLocationToSnapshot) {
            Text("AddLocationToSnapshot")
        }
        .onChange(of: addLocationToSnapshot) { _, value in
            if value {
                requestAuthorization { isGranted in
                    showingAlert = !isGranted
                }
            }
        }
        .alert("OpenSettings", isPresented: $showingAlert) {
            Button("ButtonSettings") {
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!)
                addLocationToSnapshot = false
            }
            Button("ButtonCancel", role: .cancel) {
                addLocationToSnapshot = false
            }
        }
        .accessibilityIdentifier(AccessibilityID.Settings.locationToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.addLocation)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A view component that allows the user to toggle whether to add IP address information to the snapshot.
struct AddIPAddressToSnapshotView: View {
    @Binding var addIPAddressToSnapshot: Bool
    
    var body: some View {
        Toggle(isOn: $addIPAddressToSnapshot) {
            Text("AddIPAddressToSnapshot")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.ipAddressToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.addIPAddress)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A view component that allows the user to toggle whether to add a traceroute to the snapshot,
/// and to specify the traceroute server.
struct TraceRouteToSnapshotView: View {
    @Binding var isAddTraceRouteToSnapshot: Bool
    @Binding var traceRouteServer: String
    
    var body: some View {
        Toggle(isOn: $isAddTraceRouteToSnapshot) {
            Text("AddTraceRoute")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.traceRouteToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.addTraceRoute)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        
        LabeledContent("SettingsTraceRouteServer") {
            TextField("SettingsTraceRouteServer", text: $traceRouteServer, prompt: Text("example.com"))
                .labelsHidden()
                .multilineTextAlignment(.trailing)
        }
        .disabled(isAddTraceRouteToSnapshot == false)
        .accessibilityIdentifier(AccessibilityID.Settings.traceRouteServerField)
    }
}

/// A view component that allows the user to toggle whether to save the snapshot to disk.
struct SaveSnapshotToDiskView: View {
    @Binding var isSaveSnapshotToDisk: Bool
    let browse: () -> Void
    
    var body: some View {
        HStack(spacing: DesignSystem.Spacing.sm) {
            Text("SaveSnapshotToDisk")
            Spacer()
            Button("Browse", action: browse)
                .help("BrowseLocalFolderHelp")
                .accessibilityIdentifier(AccessibilityID.Settings.browseLocalButton)
                .accessibilityLabel(Text("BrowseLocalFolderHelp"))
            Toggle(isOn: $isSaveSnapshotToDisk) {
                Text("SaveSnapshotToDisk")
            }
            .labelsHidden()
            .accessibilityIdentifier(AccessibilityID.Settings.saveToDiskToggle)
            .accessibilityLabel(AccessibilityLabel.Settings.saveToDisk)
            .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        }
    }
}

/// A view component that allows the user to select the JPEG compression quality for snapshots.
struct SnapshotQualityView: View {
    @Binding var snapshotQuality: SnapshotQuality
    
    var body: some View {
        Picker(selection: $snapshotQuality) {
            Text("SnapshotQualityLow").tag(SnapshotQuality.low)
            Text("SnapshotQualityMedium").tag(SnapshotQuality.medium)
            Text("SnapshotQualityHigh").tag(SnapshotQuality.high)
            Text("SnapshotQualityOriginal").tag(SnapshotQuality.original)
        } label: {
            Text("SnapshotQuality")
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier(AccessibilityID.Settings.snapshotQualityPicker)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotQuality)
    }
}

/// A view component that allows the user to choose between a photo and a video.
struct SnapshotOutputTypeView: View {
    @Binding var outputType: CaptureOutputType
    
    var body: some View {
        Picker(selection: $outputType) {
            Text("OutputTypePhoto").tag(CaptureOutputType.photo)
            Text("OutputTypeVideo").tag(CaptureOutputType.video)
        } label: {
            Text("OutputType")
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier(AccessibilityID.Settings.outputTypePicker)
        .accessibilityLabel(AccessibilityLabel.Settings.outputType)
    }
}

/// A view component that allows the user to set the video length.
@MainActor
struct VideoDurationView: View {
    @Binding var videoDuration: Int
    
    var body: some View {
        Stepper(value: $videoDuration, in: SnapshotSettings.videoDurationRange) {
            StableCountLabel(key: "VideoDuration %d", count: videoDuration, range: SnapshotSettings.videoDurationRange)
        }
        .accessibilityIdentifier(AccessibilityID.Settings.videoDurationStepper)
        .accessibilityLabel(AccessibilityLabel.Settings.videoDuration(videoDuration))
    }
}

/// A view component that allows the user to select the capture size for photos and videos.
struct SnapshotOutputSizeView: View {
    @Binding var outputSize: CameraSnapConfiguration.OutputSize
    
    var body: some View {
        Picker(selection: $outputSize) {
            ForEach(CameraSnapConfiguration.OutputSize.allCases, id: \.self) { size in
                Text(LocalizedStringKey(size.rawValue)).tag(size)
            }
        } label: {
            Text("OutputSize")
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier(AccessibilityID.Settings.outputSizePicker)
        .accessibilityLabel(AccessibilityLabel.Settings.outputSize)
    }
}

/// A view component that allows the user to choose how long local capture files are kept.
struct KeepFilesView: View {
    @Binding var keepFiles: RetentionPeriod
    let pendingKeepFiles: RetentionPeriod?
    let confirm: (RetentionPeriod) -> Void
    let cancel: () -> Void
    
    /// The footnote is the footer of the form section that holds this row.
    var body: some View {
        Picker(selection: $keepFiles) {
            ForEach(RetentionPeriod.allCases, id: \.self) { period in
                Text(period.title).tag(period)
            }
        } label: {
            Text("KeepFiles")
        }
        .pickerStyle(.menu)
        .accessibilityIdentifier(AccessibilityID.Settings.keepFilesPicker)
        .accessibilityLabel(AccessibilityLabel.Settings.keepFiles)
        .alert("KeepFilesConfirmTitle", isPresented: isConfirming, presenting: pendingKeepFiles) { period in
            Button("KeepFilesConfirmButton", role: .destructive) { confirm(period) }
            Button("ButtonCancel", role: .cancel, action: cancel)
        } message: { period in
            Text(String(format: NSLocalizedString("KeepFilesConfirmMessage %@", comment: ""), period.title))
        }
    }
    
    private var isConfirming: Binding<Bool> {
        Binding(get: { pendingKeepFiles != nil }, set: {
            if !$0 {
                cancel()
            }
        })
    }
}

/// A view component that allows the user to toggle iCloud synchronization.
struct ICloudSyncView: View {
    @Binding var isICloudSyncEnable: Bool
    /// Settings passes it; the first-launch screen leaves it out and shows no Browse button.
    var browse: (() -> Void)?
    
    var body: some View {
        let isSignedOut = FileManager.default.ubiquityIdentityToken == nil
        HStack(spacing: DesignSystem.Spacing.sm) {
            Text("SyncWithiCloud")
                .foregroundStyle(isSignedOut ? DesignSystem.Colors.secondaryText : .primary)
            Spacer()
            if let browse {
                Button("Browse", action: browse)
                    .disabled(isSignedOut)
                    .help(isSignedOut ? "SyncWithiCloudHelp" : "BrowseICloudFolderHelp")
                    .accessibilityIdentifier(AccessibilityID.Settings.browseICloudButton)
                    .accessibilityLabel(Text("BrowseICloudFolderHelp"))
            }
            Toggle(isOn: $isICloudSyncEnable) {
                Text("SyncWithiCloud")
            }
            .labelsHidden()
            .disabled(isSignedOut)
            .help("SyncWithiCloudHelp")
            .accessibilityIdentifier(AccessibilityID.Settings.iCloudToggle)
            .accessibilityLabel(AccessibilityLabel.Settings.syncICloud)
            .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        }
    }
}

/// A view component that provides options for synchronizing with Dropbox.
/// It shows different options based on whether the user is already authenticated with Dropbox.
struct DropboxView: View {
    @Binding var isDropboxEnable: Bool
    @Binding var dropboxName: String
    
    var body: some View {
        HStack(spacing: DesignSystem.Spacing.sm) {
            // The account name sits under the title, so a long name wraps instead of crowding the button.
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
                Text("SyncWithDropbox")
                if dropboxName.isEmpty == false {
                    Text(dropboxName)
                        .font(DesignSystem.Typography.footnote)
                        .foregroundStyle(DesignSystem.Colors.secondaryText)
                }
            }
            Spacer()
            if dropboxName.isEmpty == false {
                Button("Logout") {
                    DropboxNotifier.logout()
                    dropboxName = ""
                }
                .disabled(isDropboxEnable == false)
                .accessibilityIdentifier(AccessibilityID.Settings.dropboxLogoutButton)
            } else {
                Button("Authorize") {
                    DropboxNotifier.authorize(on: NSViewController())
                }
                .disabled(isDropboxEnable == false)
                .accessibilityIdentifier(AccessibilityID.Settings.dropboxAuthButton)
            }
            Toggle(isOn: $isDropboxEnable) {
                Text("SyncWithDropbox")
            }
            .labelsHidden()
            .accessibilityIdentifier(AccessibilityID.Settings.dropboxToggle)
            .accessibilityLabel(AccessibilityLabel.Settings.syncDropbox)
            .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        }
    }
}

/// A view component that allows the user to toggle local notifications.
struct LocalNotificationView: View {
    @Binding var isLocalNotificationEnable: Bool
    
    var body: some View {
        Toggle(isOn: $isLocalNotificationEnable) {
            Text("PushLocalNotification")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.notificationToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.localNotification)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

#if DEBUG
    #Preview("Save snapshot rows") {
        @Previewable @State var keepLast = 10
        @Previewable @State var sendMail = true
        @Previewable @State var mailRecipient = "owner@example.com"
        @Previewable @State var addLocation = false
        @Previewable @State var addIPAddress = true
        @Previewable @State var addTraceRoute = true
        @Previewable @State var traceRouteServer = "example.com"
        @Previewable @State var saveToDisk = true
        @Previewable @State var quality = SnapshotQuality.medium
        @Previewable @State var outputType = CaptureOutputType.video
        @Previewable @State var videoDuration = 5
        @Previewable @State var outputSize = CameraSnapConfiguration.OutputSize.allCases[0]
        @Previewable @State var keepFiles = RetentionPeriod.oneMonth
        @Previewable @State var iCloud = true
        @Previewable @State var dropbox = true
        @Previewable @State var dropboxName = "owner@example.com"
        @Previewable @State var localNotification = true
        
        Form {
            Section {
                KeepLastCountView(keepLastActionsCount: $keepLast)
                SendNotificationToMailView(isSendNotificationToMail: $sendMail, mailRecipient: $mailRecipient)
                AddLocationToSnapshotView(addLocationToSnapshot: $addLocation) { completion in completion(true) }
                AddIPAddressToSnapshotView(addIPAddressToSnapshot: $addIPAddress)
                TraceRouteToSnapshotView(isAddTraceRouteToSnapshot: $addTraceRoute, traceRouteServer: $traceRouteServer)
                SaveSnapshotToDiskView(isSaveSnapshotToDisk: $saveToDisk, browse: {})
                SnapshotQualityView(snapshotQuality: $quality)
                SnapshotOutputTypeView(outputType: $outputType)
                VideoDurationView(videoDuration: $videoDuration)
                SnapshotOutputSizeView(outputSize: $outputSize)
                KeepFilesView(keepFiles: $keepFiles, pendingKeepFiles: nil, confirm: { _ in }, cancel: {})
                ICloudSyncView(isICloudSyncEnable: $iCloud, browse: {})
                DropboxView(isDropboxEnable: $dropbox, dropboxName: $dropboxName)
                LocalNotificationView(isLocalNotificationEnable: $localNotification)
            }
        }
        .formStyle(.grouped)
        .frame(width: 480)
    }
    
    #Preview("Keep files confirmation") {
        @Previewable @State var keepFiles = RetentionPeriod.oneYear
        
        Form {
            KeepFilesView(keepFiles: $keepFiles, pendingKeepFiles: .oneWeek, confirm: { _ in }, cancel: {})
        }
        .formStyle(.grouped)
        .frame(width: 480)
    }
#endif

// MARK: - Test Info

// @test-file: Tests/Utils/PluralLocalizationTests.swift
// @related-tests: Tests/ViewModels/SettingsViewModelTests.swift
// @test-coverage: Visible keep-last and video-duration labels share count forms with VoiceOver.
