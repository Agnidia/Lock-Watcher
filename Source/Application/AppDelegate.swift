//
//  AppDelegate.swift
//
//  Created on 27.08.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit

/// Acts as the main delegate for the application, handling app lifecycle events and configurations.
///
/// `@MainActor` isolation ensures all UI operations occur on the main thread.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Owns the app's object graph; the delegate callbacks are forwarded to it.
    let viewModel: AppDelegateModelProtocol
    
    init(viewModel: AppDelegateModelProtocol) {
        self.viewModel = viewModel
    }
    
    override convenience init() {
        self.init(viewModel: AppDelegateModel())
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        viewModel.setup(with: notification)
    }
    
    /// Handles URLs passed to the application upon opening.
    /// Only the Dropbox OAuth callback is acted on; other URLs are ignored.
    func application(_ application: NSApplication, open urls: [URL]) {
        guard viewModel.checkDropboxAuth(urls: urls) == false else { return }
    }
}
