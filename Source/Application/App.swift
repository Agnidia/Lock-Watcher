//
//  App.swift
//
//  Created on 29.06.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// Represents the main entry point of the application.
/// Declares only the Settings scene; the status item and its popover are AppKit objects behind ``AppDelegate``.
@main
struct MainApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            SettingsView()
                .environment(appDelegate.viewModel.settingsViewModel)
        }
    }
}
