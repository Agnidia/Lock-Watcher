//
//  AlertTriggerCases.swift
//
//  Created on 13.11.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// What fired a capture. The raw value is the `trigger` field of the push payload, so the Mac and the companion must agree on it; each app adds its own names and symbols in an extension.
public enum AlertTrigger: String, CaseIterable, Sendable {
    /// The initial value before any trigger has fired, so it marks a manual capture taken that early.
    case setup
    case onWakeUp
    case onWrongPassword
    case onBatteryPower
    case onACPower
    /// Only removable or external physical media, not every USB device.
    case usbConnected
    /// The screen was unlocked after a lock.
    case logedIn
    case displayAttached
    case locationChanged
    case lockedInput
    /// Replaces the real trigger while image-capture debugging is on.
    case debug
}
