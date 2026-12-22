//
//  XPCPowerProtocol.swift
//
//  Created on 06.01.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// Power source monitoring offered by the XPCPower service.
@objc
public protocol XPCPowerProtocol {
    /// Calls `replyBlock` with an `IGRPowerMode` value on each switch between battery and AC after the first
    /// reading. It runs a run loop on the connection's queue, so later messages on that connection wait.
    @objc
    func startCheckPower(_ replyBlock: @escaping (NSInteger) -> Void)
    /// Drops the reply block and removes the power notification source.
    @objc
    func stopCheckPower()
}
