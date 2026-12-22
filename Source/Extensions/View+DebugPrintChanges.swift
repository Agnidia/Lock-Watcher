//
//  View+DebugPrintChanges.swift
//
//  Created on 01.01.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

extension View {
    /// Prints what made the view update, through SwiftUI's `_printChanges()`; does nothing in Release builds.
    @inline(__always)
    static func logViewChanges() {
        #if DEBUG
        _printChanges()
        #endif
    }
}
