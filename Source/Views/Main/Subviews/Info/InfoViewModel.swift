//
//  InfoViewModel.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Observation
import SwiftUI

/// A view model designed to manage the data and behaviors for the information section.
@Observable
@MainActor
final class InfoViewModel {
    let thiefManager: ThiefManagerProtocol
    
    init(thiefManager: ThiefManagerProtocol) {
        self.thiefManager = thiefManager
    }
    
    func debugTitle() -> Text {
        Text("Debug")
    }
    
    func debugTrigger() {
        Task {
            _ = await thiefManager.detectedTrigger()
        }
    }
    
    func cleanTitle() -> Text {
        Text("Clean")
    }
    
    /// Cleans all data: resets database and app settings to defaults.
    func cleanAll() {
        thiefManager.cleanAll()
    }
    
    func openSettingsTitle() -> Text {
        Text("ButtonSettings")
    }
    
    func openSettings() {
        NSApplication.displaySettingsWindow()
    }
    
    func companionTitle() -> Text {
        Text("ButtonCompanion")
    }
    
    /// The App Store page of the iPhone companion.
    let companionUrl: URL = CompanionDownloadView.storeURL
    
    func quitAppTitle() -> Text {
        Text("Quit")
    }
    
    /// Quits the application.
    /// Ends the process with `exit`, so no AppKit termination callbacks run.
    func quitApp() {
        exit(0)
    }
    
    let linkText: String = "© Agnidia 2008 - 2026"
    
    let linkUrl: URL = .init(string: "https://agnidia.com")!
}
