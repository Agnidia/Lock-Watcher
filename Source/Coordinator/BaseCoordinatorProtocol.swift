//
//  BaseCoordinatorProtocol.swift
//
//  Created on 29.06.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// Defines the protocol for coordinating the display and control of windows within the app.
@MainActor
protocol BaseCoordinatorProtocol {
    /// Displays the main application window.
    /// With protection on, authenticates first. The window can appear after this call returns, and stays
    /// closed when authentication fails or is cancelled.
    func displayMainWindow()
    
    /// Closes the main application window.
    func closeMainWindow()
    
    /// Toggles the visibility of the main application window.
    func toggleMainWindow()
    
    /// Displays the first launch window if the app is being started for the first time.
    /// - Parameters:
    ///   - closeClosure: Invoked when setup succeeds and the window closes itself. Not invoked on later
    ///     launches, or when the user closes the window before setup succeeds.
    func displayFirstLaunchWindowIfNeed(closeClosure: @escaping Commons.EmptyClosure)
    
    /// Displays the settings window.
    func displaySettingsWindow()
}

/// A preview implementation of the BaseCoordinatorProtocol used for testing or design purposes.
final class MainCoordinatorPreview: BaseCoordinatorProtocol {
    func displayMainWindow() {}
    
    func closeMainWindow() {}
    
    func toggleMainWindow() {}
    
    /// Displays the first launch window if needed (no-op in preview).
    /// - Parameter closeClosure: A closure that is called when the window is closed.
    func displayFirstLaunchWindowIfNeed(closeClosure: @escaping Commons.EmptyClosure = {}) {}
    
    func displaySettingsWindow() {}
}
