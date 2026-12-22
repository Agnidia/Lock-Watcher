//
//  FirstLaunchViewModel.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Combine
import Observation
import SwiftUI

/// The view model for the first launch view.
/// Goes from `idle` through `progress` to `success` or `fault`. After success it counts down, then calls
/// the close closure.
@Observable
@MainActor
final class FirstLaunchViewModel: DomainViewConstantProtocol {
    // MARK: - DomainViewConstantProtocol
    
    var viewSettings: FirstLaunchDomain = .init()
    
    typealias DomainViewConstant = FirstLaunchDomain
    
    // MARK: - Dependency injection
    
    private var settings: AppSettingsProtocol
    
    private var thiefManager: ThiefManagerProtocol
    
    private let locationAuthorization: LocationAuthorizationProviding
    
    @ObservationIgnored
    private var closeClosure: Commons.EmptyClosure
    
    // MARK: - Variables
    
    /// The current state of the view.
    /// Uses `didSet` to trigger side effects when state changes.
    private(set) var state: StateMode = .idle {
        didSet {
            handleStateChange(state)
        }
    }
    
    /// Countdown after success before closing the window.
    private(set) var successCountDown = AppSettings.firstLaunchSuccessCount
    
    @ObservationIgnored
    lazy var safeArea = CGSize(width: viewSettings.window.width - ViewConstants.padding, height: viewSettings.window.height - ViewConstants.padding)
    
    var isNeedRestart: Bool = false
    
    var isNeedRestartBinding: Binding<Bool> {
        Binding(
            get: { self.isNeedRestart },
            set: { self.isNeedRestart = $0 }
        )
    }
    
    var showingAlert = false
    
    var showingAlertBinding: Binding<Bool> {
        Binding(
            get: { self.showingAlert },
            set: { self.showingAlert = $0 }
        )
    }
    
    private var timer: Timer?
    
    @ObservationIgnored
    lazy var firstLaunchOptionsViewModel: FirstLaunchOptionsViewModel = {
        FirstLaunchOptionsViewModel(settings: settings, locationAuthorization: locationAuthorization)
    }()
    
    // MARK: - Combine
    
    @ObservationIgnored
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initializer
    
    init(settings: AppSettingsProtocol, thiefManager: ThiefManagerProtocol, locationAuthorization: LocationAuthorizationProviding = LocationAuthorizationService(), closeClosure: @escaping Commons.EmptyClosure) {
        self.settings = settings
        self.thiefManager = thiefManager
        self.locationAuthorization = locationAuthorization
        self.closeClosure = closeClosure
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - ViewBuilder Methods
    
    func takeSnapshotTitle() -> Text {
        Text("TakeSnapshotAndStart")
    }
    
    /// Moves to `progress`, which asks for camera access and captures a real first snapshot.
    func takeSnapshot() {
        state = .progress
    }
    
    func openSettingsAlertTitle() -> Text {
        Text("OpenSettings")
    }
    
    func openSettingsTitle() -> Text {
        Text("ButtonSettings")
    }
    
    /// Opens the Camera privacy pane in System Settings.
    func openSettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!)
    }
    
    func cancelSettingsTitle() -> Text {
        Text("ButtonCancel")
    }
    
    /// An empty placeholder whose appearance sets `state` back to `idle`.
    func restartView() -> some View {
        Text("")
            .onAppear { [weak self] in
                self?.state = .idle
            }
    }
    
    // MARK: - Private Methods
    
    /// Handles state changes and triggers appropriate side effects.
    private func handleStateChange(_ state: StateMode) {
        switch state {
        case .idle:
            isNeedRestart = false
        case .progress:
            simulateTrigger()
        case .success:
            startTimerToCloseWindow()
        case .fault:
            showingAlert = true
        case .anonymous, .authorised:
            break
        }
    }
    
    /// Asks for camera access, then captures; a denial or a failed capture ends in `fault`.
    private func simulateTrigger() {
        PermissionsUtils.updateCameraPermissions { [weak self] isGranted in
            Task { @MainActor in
                guard let self else { return }
                if isGranted {
                    let success = await self.thiefManager.detectedTrigger()
                    self.state = success ? .success : .fault
                } else {
                    self.state = .fault
                }
            }
        }
    }
    
    /// Starts a timer to close the window after the success countdown is completed.
    private func startTimerToCloseWindow() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.successCountDown == .zero {
                    self.stopTimer()
                    self.closeClosure()
                } else {
                    self.successCountDown -= 1
                }
            }
        }
    }
}

// MARK: - Test Info

// @test-file: Tests/ViewModels/FirstLaunchViewModelTests.swift

#if DEBUG
    extension FirstLaunchViewModel {
        static var preview: FirstLaunchViewModel {
            FirstLaunchViewModel(settings: AppSettingsPreview(), thiefManager: ThiefManagerPreview(), closeClosure: {})
        }
    }
#endif
