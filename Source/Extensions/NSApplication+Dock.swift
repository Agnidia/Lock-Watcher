//
//  NSApplication+Dock.swift
//
//  Created on 30.06.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit

/// Protocol to abstract the behavior related to setting the activation policy of an application.
protocol ApplicationPolicyProtocol {
    /// Sets the application's activation policy.
    ///
    /// - Parameter policy: The activation policy to set.
    /// - Returns: The activation policy that was set.
    @MainActor
    @discardableResult
    func setActivation(policy: NSApplication.ActivationPolicy) -> NSApplication.ActivationPolicy
}

extension NSApplication: ApplicationPolicyProtocol {
    /// Implementation of `setActivation(policy:)` for `NSApplication`.
    ///
    /// - Parameter policy: The activation policy to set.
    /// - Returns: The activation policy that was set, or `.regular` if the policy could not be set.
    @MainActor
    @objc
    @discardableResult
    func setActivation(policy: ActivationPolicy) -> ActivationPolicy {
        NSApp.setActivationPolicy(policy) ? policy : .regular
    }
}

extension NSApplication {
    /// Shows or hides the Dock icon by switching the activation policy.
    /// Either way, it also activates the app and brings its first window to the front.
    static func setDockIcon(hidden: Bool, app: NSApplication & ApplicationPolicyProtocol = NSApplication.shared) {
        let policy: NSApplication.ActivationPolicy = hidden ? .accessory : .regular
        app.setActivation(policy: policy)
        app.activate(ignoringOtherApps: true)
        app.windows.first?.orderFrontRegardless()
    }
}
