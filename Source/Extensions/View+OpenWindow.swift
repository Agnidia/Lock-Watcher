//
//  View+OpenWindow.swift
//
//  Created on 26.01.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

extension View {
    /// Shows the view in a new titled window, sized to fit the content and centred.
    /// The window is released when it closes.
    @discardableResult
    func openInWindow(title: String, sender: Any?) -> NSWindow {
        let controller = NSHostingController(rootView: self)
        let window = NSWindow(contentViewController: controller)
        
        window.styleMask = [.closable, .titled]
        
        window.contentViewController = controller
        
        window.title = title
        
        window.isReleasedWhenClosed = true
        
        // Force layout to calculate SwiftUI content size before centering.
        controller.view.layoutSubtreeIfNeeded()
        window.setContentSize(controller.view.fittingSize)
        
        window.center()
        
        window.makeKeyAndOrderFront(sender)
        
        return window
    }
}
