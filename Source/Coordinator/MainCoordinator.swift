//
//  MainCoordinator.swift
//
//  Created on 29.06.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import SwiftUI

/// `MainCoordinator` manages and coordinates the main window of the application, especially its display and authentication.
@MainActor
final class MainCoordinator: BaseCoordinatorProtocol {
    // MARK: - Dependency Injection
    
    private var settings: AppSettingsProtocol
    
    private let authManager: AuthenticationManager
    
    /// Captures and records incidents; shared with the view models this coordinator creates.
    private var thiefManager: ThiefManagerProtocol
    
    private let locationAuthorization: LocationAuthorizationProviding
    
    // MARK: - Variables
    
    private lazy var mainViewModel = MainViewModel(thiefManager: thiefManager)
    
    private let logger: LogProtocol
    
    @MainActor
    private lazy var mainPopover: NSPopover = {
        let popover = NSPopover()
        popover.behavior = .transient
        popover.animates = false
        popover.contentViewController = NSViewController()
        let root = MainView(viewModel: mainViewModel)
        let hostingView = NSHostingView(rootView: root)
        popover.contentViewController?.view = hostingView
        
        return popover
    }()
    
    private let statusBarButton: NSStatusBarButton
    
    private var firstLaunchWindow: NSWindow?
    
    // MARK: - Initialiser
    
    /// `locationAuthorization` is passed on to the first-launch window, which asks for location access.
    init(logger: LogProtocol = Log(category: .coordinator), settings: AppSettingsProtocol, thiefManager: ThiefManagerProtocol, statusBarButton: NSStatusBarButton, securityUtil: SecurityUtilProtocol, locationAuthorization: LocationAuthorizationProviding = LocationAuthorizationService()) {
        self.logger = logger
        self.settings = settings
        self.thiefManager = thiefManager
        self.locationAuthorization = locationAuthorization
        self.statusBarButton = statusBarButton
        authManager = .init(logger: logger, securityUtil: securityUtil)
    }
    
    // MARK: - Public Functions
    
    /// Authenticates when protection is on, then opens the popover and resets the status icon.
    /// Returns before the popover appears.
    func displayMainWindow() {
        Task { @MainActor in
            if await authenticateIfNeeded() {
                statusBarButton.image = .statusBarIcon()
                showPopover(for: statusBarButton)
            }
        }
    }
    
    /// Fails closed: a cancel returns false, and a thrown error is presented and returns false.
    /// Known gap: with no saved password and no biometry, ``AuthenticationManager`` lets the user in.
    private func authenticateIfNeeded() async -> Bool {
        if !settings.options.isProtected {
            return true
        } else {
            do {
                return try await authManager.authenticate(with: settings.options.authSettings)
            } catch {
                NSApp.presentError(error)
                return false
            }
        }
    }
    
    func closeMainWindow() {
        closePopover(statusBarButton)
    }
    
    func toggleMainWindow() {
        if mainPopover.isShown {
            closeMainWindow()
        } else {
            displayMainWindow()
        }
    }
    
    /// Displays a window on the first launch of the app.
    /// The first-launch flag is cleared before the window opens, so a quit during setup does not show it again.
    ///
    /// - Parameter closeClosure: Invoked when setup succeeds and the window closes itself.
    func displayFirstLaunchWindowIfNeed(closeClosure: @escaping Commons.EmptyClosure) {
        if settings.options.isFirstLaunch {
            settings.options.isFirstLaunch = false
            let firstLaunchViewModel = FirstLaunchViewModel(
                settings: settings,
                thiefManager: thiefManager,
                locationAuthorization: locationAuthorization,
                closeClosure: { [weak self] in
                    self?.firstLaunchWindow?.close()
                    closeClosure()
                }
            )
            
            firstLaunchWindow = FirstLaunchView()
                .environment(firstLaunchViewModel)
                .openInWindow(title: NSLocalizedString("FirstLaunchSetup", comment: ""), sender: self)
        }
    }
    
    func displaySettingsWindow() {
        NSApplication.displaySettingsWindow()
    }
    
    // MARK: - Private Functions
    
    /// Displays the popover below the provided status bar button.
    ///
    /// - Parameter button: The status bar button.
    private func showPopover(for button: NSStatusBarButton) {
        mainPopover.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
    }
    
    /// Closes the popover.
    ///
    /// - Parameter sender: The UI component triggering the close action.
    private func closePopover(_ sender: NSStatusBarButton?) {
        mainPopover.performClose(sender)
    }
}

// MARK: - Test Info

// @test-file: Tests/Coordinator/MainCoordinatorTest.swift
