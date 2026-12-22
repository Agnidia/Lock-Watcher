//
//  AppDelegateModel.swift
//
//  Created on 27.08.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import UserNotifications

/// Protocol defining the app delegate model interface.
///
/// `@MainActor` isolation is required because the model manages UI components.
@MainActor
protocol AppDelegateModelProtocol {
    /// The settings view model for injection into the settings view.
    var settingsViewModel: SettingsViewModel { get }
    
    /// Setup and processes local notifications.
    /// Call once, at the end of launch. Hides the Dock icon, shows first-launch setup when due, and opens
    /// the incident whose notification launched the app.
    func setup(with localNotification: Notification)
    
    /// Checks and completes Dropbox authentication if URL contains the Dropbox key.
    /// Returns true when a URL matched. The exchange finishes later, so true does not mean success.
    func checkDropboxAuth(urls: [URL]) -> Bool
}

/// Application delegate model managing core app components.
///
/// `@MainActor` isolation ensures all UI-related state is accessed from the main thread.
/// Dependencies are built on first use and shared by the popover and the settings window.
@MainActor
final class AppDelegateModel: AppDelegateModelProtocol {
    private lazy var settings = AppSettings()
    
    private lazy var locationAuthorizationService = LocationAuthorizationService()
    
    private lazy var triggerManager: TriggerManagerProtocol = TriggerManager(locationAuthorization: locationAuthorizationService)
    
    /// Manages "Thief" operations based on provided settings.
    /// Every incident except the setup shot switches the status item to the alert icon.
    private lazy var thiefManager: ThiefManagerProtocol = ThiefManager(settings: settings, triggerManager: triggerManager) { [weak self] dto in
        // MainActor hop is required since ThiefClosure is @Sendable
        Task { @MainActor in
            self?.statusBarItem.button?.image = .statusBarIcon(triggered: dto.triggerType != .setup)
        }
    }
    
    /// Coordinates the manipulation and display of application windows.
    /// Traps on first use if the status item has no button.
    private lazy var coordinator: any BaseCoordinatorProtocol = { [unowned self] in
        guard let button = statusBarItem.button else {
            fatalError("Impossible to construct main coordinator, status bar button is missing.")
        }
        
        return MainCoordinator(settings: settings, thiefManager: thiefManager, statusBarButton: button, securityUtil: SecurityUtil(), locationAuthorization: locationAuthorizationService)
    }()
    
    private(set) lazy var settingsViewModel: SettingsViewModel = .init(settings: settings, thiefManager: thiefManager, locationAuthorization: locationAuthorizationService, push: .live())
    
    /// Invites the owner once to install and pair the iPhone companion.
    private lazy var companionPrompt = CompanionPromptManager(settings: settings, store: APNsCredentialStore(), presenter: CompanionPromptPresenter())
    
    private lazy var statusBarItem: NSStatusItem = {
        let statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusBarItem.button?.imageScaling = .scaleProportionallyDown
        statusBarItem.button?.action = #selector(toggleMainWindow)
        statusBarItem.button?.target = self
        statusBarItem.button?.image = .statusBarIcon()
        statusBarItem.length = NSStatusItem.squareLength
        
        return statusBarItem
    }()
    
    /// Setup and processes local notifications.
    func setup(with localNotification: Notification) {
        applyTheme()
        
        coordinator.displayFirstLaunchWindowIfNeed { [weak self] in self?.coordinator.displayMainWindow() }
        
        // A unit-test host must not show UI or touch the Keychain.
        if !LaunchEnvironment.isHostingTests {
            companionPrompt.applicationDidLaunch()
        }
        
        if let response = localNotification.userInfo?[NSApplication.launchUserNotificationUserInfoKey] as? UNNotificationResponse {
            thiefManager.showSnapshot(identifier: response.notification.request.identifier)
        }
    }
    
    /// Applies the application theme (hides the dock icon in this case).
    private func applyTheme() {
        NSApplication.setDockIcon(hidden: true)
    }
    
    @objc
    private func toggleMainWindow() {
        coordinator.toggleMainWindow()
    }
    
    /// Checks and completes Dropbox authentication if URL contains the Dropbox key.
    func checkDropboxAuth(urls: [URL]) -> Bool {
        if let url = urls.first(where: { $0.absoluteString.contains(Secrets.dropboxKey) }) {
            Task {
                _ = await thiefManager.completeDropboxAuthWith(url: url)
            }
            
            return true
        }
        
        return false
    }
}

// MARK: - Test Info

// @test-file: Tests/Application/MainAppTest.swift
