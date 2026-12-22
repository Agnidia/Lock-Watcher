//
//  NSApplication+Settings.swift
//
//  Created on 29.06.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import SwiftUI

extension NSApplication {
    /// Sends the undocumented `showSettingsWindow:` action, then activates the app.
    /// Known gap: the result is not checked, so a system that ignores the action shows no window.
    static func displaySettingsWindow() {
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        
        NSApp.activate(ignoringOtherApps: true)
    }
}
