//
//  SettingsViewModel.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import CameraSnap
import Combine
import Observation
import SwiftUI

/// ViewModel for handling the settings and configuration of the app.
/// Bindings write straight through to the settings, which are not observable themselves. Views refresh
/// because ``AppSettingsProtocol`` is not class-bound, so a write through it mutates the observed property.
@Observable
@MainActor
final class SettingsViewModel: DomainViewConstantProtocol {
    // MARK: - DomainViewConstantProtocol
    
    typealias DomainViewConstant = SettingsDomain
    
    var viewSettings: SettingsDomain = .init()
    
    // MARK: - Types
    
    typealias SettingsTriggerWatchBlock = Commons.TriggerClosure
    
    // MARK: - Dependency injection
    
    @ObservationIgnored
    private var thiefManager: ThiefManagerProtocol
    
    private var settings: AppSettingsProtocol
    
    @ObservationIgnored
    private let locationAuthorization: LocationAuthorizationProviding
    
    @ObservationIgnored
    let push: PushPairingViewModel
    
    @ObservationIgnored
    private let folders: any FolderOpening
    
    @ObservationIgnored
    private var authorizationObservation: LocationAuthorizationObservation?
    
    /// Bumped so that views read the location status again, because Observation cannot track it.
    private var authorizationRevision = 0
    
    // MARK: - Variables
    
    var isInfoHidden = true
    
    var isAccessGranted = true
    
    // MARK: - Bindings for UI settings
    
    /// The settings page shown in the detail pane; an unknown stored value falls back to the first page.
    var selectedPage: Binding<SettingsPage> {
        Binding<SettingsPage>(get: {
            self.settings.ui.lastSettingsPage.flatMap(SettingsPage.init(rawValue:)) ?? .capture
        }, set: {
            self.settings.ui.lastSettingsPage = $0.rawValue
        })
    }
    
    var isProtected: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.options.isProtected
        }, set: {
            self.settings.options.isProtected = $0
        })
    }
    
    var authSettings: Binding<AuthSettings> {
        .init(
            get: { [self] in
                settings.options.authSettings
            },
            set: { [self] in
                settings.options.authSettings = $0
            }
        )
    }
    
    // MARK: - Bindings for Trigger settings
    
    var isUseSnapshotOnWakeUp: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnWakeUp
        }, set: {
            self.settings.triggers.isUseSnapshotOnWakeUp = $0
        })
    }
    
    var isUseSnapshotOnLogin: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnLogin
        }, set: {
            self.settings.triggers.isUseSnapshotOnLogin = $0
        })
    }
    
    var isUseSnapshotOnWrongPassword: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnWrongPassword
        }, set: {
            self.settings.triggers.isUseSnapshotOnWrongPassword = $0
        })
    }
    
    var isUseSnapshotOnSwitchToBatteryPower: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnSwitchToBatteryPower
        }, set: {
            self.settings.triggers.isUseSnapshotOnSwitchToBatteryPower = $0
        })
    }
    
    var isUseSnapshotOnUSBMount: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnUSBMount
        }, set: {
            self.settings.triggers.isUseSnapshotOnUSBMount = $0
        })
    }
    
    var isUseSnapshotOnDisplayAttach: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnDisplayAttach
        }, set: {
            self.settings.triggers.isUseSnapshotOnDisplayAttach = $0
        })
    }
    
    /// On only while access is granted or a request is pending, so a revoked grant reads as off without
    /// clearing the stored choice.
    var isUseSnapshotOnLocationChange: Binding<Bool> {
        Binding<Bool>(get: {
            _ = self.authorizationRevision
            let status = self.locationAuthorization.authorizationStatus
            return self.settings.triggers.isUseSnapshotOnLocationChange
                && (status == .authorizedAlways || (status == .notDetermined && self.locationAuthorization.isRequestPending))
        }, set: {
            guard self.settings.triggers.isUseSnapshotOnLocationChange != $0 else { return }
            self.settings.triggers.isUseSnapshotOnLocationChange = $0
            self.authorizationRevision += 1
            self.updateGeofenceTrigger(enabled: $0)
        })
    }
    
    var locationChangeDistance: Binding<Int> {
        Binding<Int>(get: {
            self.settings.triggers.locationChangeDistance
        }, set: {
            self.settings.triggers.locationChangeDistance = TriggerSettings.clampedLocationChangeDistance($0)
        })
    }
    
    var isUseSnapshotOnLockedInput: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.triggers.isUseSnapshotOnLockedInput
        }, set: {
            self.settings.triggers.isUseSnapshotOnLockedInput = $0
        })
    }
    
    var lockedInputDelay: Binding<Int> {
        Binding<Int>(get: {
            self.settings.triggers.lockedInputDelay
        }, set: {
            self.settings.triggers.lockedInputDelay = TriggerSettings.clampedLockedInputDelay($0)
        })
    }
    
    // MARK: - Bindings for Options settings
    
    var keepLastActionsCount: Binding<Int> {
        Binding<Int>(get: {
            self.settings.options.keepLastActionsCount
        }, set: {
            self.settings.options.keepLastActionsCount = $0
        })
    }
    
    var addLocationToSnapshot: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.options.addLocationToSnapshot
        }, set: {
            self.settings.options.addLocationToSnapshot = $0
        })
    }
    
    var addIPAddressToSnapshot: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.options.addIPAddressToSnapshot
        }, set: {
            self.settings.options.addIPAddressToSnapshot = $0
        })
    }
    
    var addTraceRouteToSnapshot: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.options.addTraceRouteToSnapshot
        }, set: {
            self.settings.options.addTraceRouteToSnapshot = $0
        })
    }
    
    var traceRouteServer: Binding<String> {
        Binding<String>(get: {
            self.settings.options.traceRouteServer
        }, set: {
            self.settings.options.traceRouteServer = $0
        })
    }
    
    // MARK: - Bindings for Sync settings
    
    var isSaveSnapshotToDisk: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.sync.isSaveSnapshotToDisk
        }, set: {
            self.settings.sync.isSaveSnapshotToDisk = $0
        })
    }
    
    var isSendNotificationToMail: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.sync.isSendNotificationToMail
        }, set: {
            self.settings.sync.isSendNotificationToMail = $0
        })
    }
    
    var mailRecipient: Binding<String> {
        Binding<String>(get: {
            self.settings.sync.mailRecipient
        }, set: {
            self.settings.sync.mailRecipient = $0
        })
    }
    
    var isICloudSyncEnable: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.sync.isICloudSyncEnable
        }, set: {
            self.settings.sync.isICloudSyncEnable = $0
        })
    }
    
    var isDropboxEnable: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.sync.isDropboxEnable
        }, set: {
            self.settings.sync.isDropboxEnable = $0
        })
    }
    
    var dropboxName: Binding<String> {
        Binding<String>(get: {
            self.settings.sync.dropboxName
        }, set: {
            self.settings.sync.dropboxName = $0
        })
    }
    
    var isUseSnapshotLocalNotification: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.sync.isUseSnapshotLocalNotification
        }, set: {
            self.settings.sync.isUseSnapshotLocalNotification = $0
        })
    }
    
    var isSendPushEnable: Binding<Bool> {
        Binding<Bool>(get: {
            self.settings.sync.isSendPushEnable
        }, set: {
            self.settings.sync.isSendPushEnable = $0
        })
    }
    
    // MARK: - Bindings for Snapshot settings
    
    var snapshotQuality: Binding<SnapshotQuality> {
        Binding<SnapshotQuality>(get: {
            self.settings.snapshot.quality
        }, set: {
            self.settings.snapshot.quality = $0
        })
    }
    
    var snapshotOutputType: Binding<CaptureOutputType> {
        Binding<CaptureOutputType>(get: {
            self.settings.snapshot.outputType
        }, set: {
            self.settings.snapshot.outputType = $0
        })
    }
    
    var snapshotVideoDuration: Binding<Int> {
        Binding<Int>(get: {
            self.settings.snapshot.videoDuration
        }, set: {
            let range = SnapshotSettings.videoDurationRange
            self.settings.snapshot.videoDuration = min(max($0, range.lowerBound), range.upperBound)
        })
    }
    
    var snapshotOutputSize: Binding<CameraSnapConfiguration.OutputSize> {
        Binding<CameraSnapConfiguration.OutputSize>(get: {
            self.settings.snapshot.outputSize
        }, set: {
            self.settings.snapshot.outputSize = $0
        })
    }
    
    var showsVideoDuration: Bool {
        settings.snapshot.outputType == .video
    }
    
    var showsSnapshotQuality: Bool {
        settings.snapshot.outputType == .photo
    }
    
    // MARK: - Bindings for Retention settings
    
    /// A shorter period is held in `pendingKeepFiles` until confirmed, because applying it deletes older files at once.
    var keepFiles: Binding<RetentionPeriod> {
        Binding<RetentionPeriod>(get: {
            self.settings.retention.keepFiles
        }, set: {
            self.requestKeepFiles($0)
        })
    }
    
    /// A shorter "Keep files" period waiting for the user's confirmation.
    var pendingKeepFiles: RetentionPeriod?
    
    /// Takes the period the dialog presented, so the alert's own dismissal clearing `pendingKeepFiles` first cannot drop it.
    func confirmKeepFiles(_ period: RetentionPeriod) {
        pendingKeepFiles = nil
        guard period != settings.retention.keepFiles else { return }
        commitKeepFiles(period)
    }
    
    func cancelPendingKeepFiles() {
        pendingKeepFiles = nil
    }
    
    private func requestKeepFiles(_ period: RetentionPeriod) {
        let current = settings.retention.keepFiles
        guard period != current else { return }
        let order = RetentionPeriod.allCases
        if let newIndex = order.firstIndex(of: period), let currentIndex = order.firstIndex(of: current), newIndex > currentIndex {
            pendingKeepFiles = period
        } else {
            commitKeepFiles(period)
        }
    }
    
    private func commitKeepFiles(_ period: RetentionPeriod) {
        settings.retention.keepFiles = period
        thiefManager.applyRetentionPolicy()
    }
    
    /// Called when the view appears while ``isAccessGranted`` is false.
    /// Ignored by observation as it's a callback infrastructure.
    @ObservationIgnored
    var accessGrantedBlock: Commons.EmptyClosure?
    
    // MARK: - initialiser
    
    init(settings: AppSettingsProtocol,
         thiefManager: ThiefManagerProtocol,
         locationAuthorization: LocationAuthorizationProviding = LocationAuthorizationService(),
         push: PushPairingViewModel,
         folders: any FolderOpening = FinderFolderOpener())
    {
        self.settings = settings
        self.push = push
        self.folders = folders
        self.thiefManager = thiefManager
        self.locationAuthorization = locationAuthorization
        
        authorizationObservation = locationAuthorization.observeAuthorization { [weak self] _ in
            self?.authorizationRevision += 1
        }
        
        watchDropboxUserNameUpdate()
    }
    
    /// Requests the thief manager to restart watchers based on updated settings.
    func restartWatching() {
        thiefManager.restartWatching()
    }
    
    /// Asks for location access before the geofence trigger turns on; a refusal turns the flag back off.
    func updateGeofenceTrigger(enabled: Bool) {
        guard enabled else {
            restartWatching()
            return
        }
        
        locationAuthorization.requestAuthorization { [weak self] isGranted in
            guard let self else { return }
            if !isGranted {
                settings.triggers.isUseSnapshotOnLocationChange = false
                authorizationRevision += 1
            }
            if !isGranted || settings.triggers.isUseSnapshotOnLocationChange {
                restartWatching()
            }
        }
    }
    
    func requestSnapshotLocationAuthorization(completion: @escaping @MainActor (Bool) -> Void) {
        locationAuthorization.requestAuthorization(completion: completion)
    }
    
    func refreshLocationAuthorization() {
        locationAuthorization.refreshAuthorization()
    }
    
    /// Enables or disables the location manager in the thief manager.
    func setupLocationManager(enable: Bool) {
        thiefManager.setupLocationManager(enable: enable)
    }
    
    /// Shows the folder of locally saved incidents in Finder.
    func openLocalFolder() {
        guard let url = folders.localFolder() else { return }
        folders.reveal(url)
    }
    
    /// Shows the iCloud Documents folder in Finder; resolving the container can block, so it runs off the main actor.
    func openICloudFolder() async {
        let folders = folders
        guard let url = await Task.detached(operation: { folders.iCloudFolder() }).value else { return }
        folders.reveal(url)
    }
    
    /// Observes any updates to the Dropbox user's name and updates the setting accordingly.
    private func watchDropboxUserNameUpdate() {
        Task { [weak self] in
            guard let self else { return }
            for await name in thiefManager.dropboxUserNameUpdates {
                settings.sync.dropboxName = name
            }
        }
    }
}

/// Where the incident files live, and how to show a folder to the user.
protocol FolderOpening: Sendable {
    /// The local incident folder, created when missing.
    func localFolder() -> URL?
    /// The iCloud Documents folder, created when missing; nil when iCloud is unavailable. Blocking: call off the main thread.
    func iCloudFolder() -> URL?
    /// Opens the folder in Finder.
    @MainActor
    func reveal(_ url: URL)
}

/// ``FolderOpening`` on the real file system. A failed folder creation is ignored and the URL is still returned.
struct FinderFolderOpener: FolderOpening {
    func localFolder() -> URL? {
        FileSystemUtil().incidentDirectory.flatMap(Self.created)
    }
    
    func iCloudFolder() -> URL? {
        FileManager.default.url(forUbiquityContainerIdentifier: nil)
            .map { $0.appendingPathComponent("Documents") }
            .flatMap(Self.created)
    }
    
    @MainActor
    func reveal(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
    
    private static func created(_ url: URL) -> URL? {
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

#if DEBUG
    extension SettingsViewModel {
        static var preview: SettingsViewModel {
            SettingsViewModel(settings: AppSettingsPreview(), thiefManager: ThiefManagerPreview(), push: .preview())
        }
    }
#endif

// MARK: - Test Info

// @test-file: Tests/ViewModels/SettingsViewModelTests.swift
