//
//  NSImage+SatusBar.swift
//
//  Created on 30.06.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit

extension NSImage {
    /// The menu bar icon; `triggered` selects the alert variant.
    static func statusBarIcon(triggered: Bool = false) -> NSImage? {
        if triggered {
            NSImage(named: "MenuIconAlert")
        } else {
            NSImage(named: "MenuIcon")
        }
    }
}
