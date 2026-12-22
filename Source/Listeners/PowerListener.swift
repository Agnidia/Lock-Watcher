//
//  PowerListener.swift
//
//  Created on 06.01.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// `PowerListener` observes power status changes by communicating with an XPC service.
/// This listener can detect when the system switches between battery power and AC power.
///
/// This class is `@MainActor` isolated through `BaseListenerProtocol` conformance,
/// ensuring all state mutations occur on the main thread.
final class PowerListener: BaseListenerProtocol {
    // MARK: - Types
    
    /// Enumeration representing power modes: Battery or AC.
    private enum PowerMode: Int {
        case battery = 0
        case ac = 1
    }
    
    // MARK: - Dependency injection
    
    private let logger: LogProtocol
    
    // MARK: - Variables
    
    private let kServiceName = "com.igrsoft.XPCPower"
    
    private(set) var isRunning = false
    
    private var continuation: AsyncStream<ListenerEvent>.Continuation?
    
    private lazy var connection: NSXPCConnection = {
        let connection = NSXPCConnection(serviceName: kServiceName)
        connection.remoteObjectInterface = NSXPCInterface(with: XPCPowerProtocol.self)
        connection.resume()
        
        connection.interruptionHandler = { [weak self] in
            self?.logger.error("XPCPower interrupted")
        }
        
        connection.invalidationHandler = { [weak self] in
            self?.logger.error("XPCPower invalidated")
        }
        
        return connection
    }()
    
    private lazy var service: XPCPowerProtocol = {
        connection.remoteObjectProxyWithErrorHandler { [weak self] error in
            self?.logger.error("Received error: \(error.localizedDescription)")
        } as! XPCPowerProtocol
    }()
    
    // MARK: - Initializer
    
    init(logger: LogProtocol = Log(category: .powerListener)) {
        self.logger = logger
    }
    
    deinit {
        // Deallocation releases the XPC connection; `cleanup()` does not invalidate it.
    }
    
    // MARK: - Public Methods
    
    /// Starts monitoring power source changes through the XPC power service.
    /// - Returns: A stream that yields `.onBatteryPower` or `.onACPower` when the service reports a change.
    func start() -> AsyncStream<ListenerEvent> {
        logger.debug("PowerListener Started")
        
        return AsyncStream { continuation in
            self.continuation = continuation
            self.isRunning = true
            
            // XPC callback comes from non-MainActor thread, hop to MainActor
            self.service.startCheckPower { [weak self] mode in
                Task { @MainActor in
                    self?.process(mode: mode)
                }
            }
            
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor in
                    self?.cleanup()
                }
            }
        }
    }
    
    func stop() {
        logger.debug("PowerListener Stopped")
        continuation?.finish()
        cleanup()
    }
    
    // MARK: - Private Methods
    
    private func cleanup() {
        isRunning = false
        continuation = nil
        (connection.remoteObjectProxy as? XPCPowerProtocol)?.stopCheckPower()
    }
    
    /// Any mode other than battery is yielded as `.onACPower`, which `TriggerManager` does not turn into a capture.
    private func process(mode: NSInteger) {
        let powerMode = PowerMode(rawValue: mode)
        logger.debug("Power switched to \(powerMode == .battery ? "Battery" : "AC Power")")
        
        if powerMode == .battery {
            continuation?.yield((.onBatteryPowerListener, .onBatteryPower))
        } else {
            continuation?.yield((.onBatteryPowerListener, .onACPower))
        }
    }
}
