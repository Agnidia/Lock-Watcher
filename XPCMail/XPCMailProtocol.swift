//
//  XPCMailProtocol.swift
//
//  Created on 28.03.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import CoreLocation
import Foundation

/// Incident mail, sent by the XPCMail service through the Mail app.
@objc
public protocol XPCMailProtocol {
    /// Composes and sends one message. There is no reply, so a failure is silent to the caller.
    /// Invalid `coordinates` leave the location out. `attachment` is a file path; empty attaches nothing.
    @objc
    func sendMail(_ to: String, coordinates: CLLocationCoordinate2D, attachment: String)
}
