//
//  main.swift
//
//  Created on 28.03.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// Sets up each incoming connection of the service.
/// Trust boundary: the peer is not checked. Reach is limited only by this being a service bundled in the app.
final class XPCAuthenticationDelegate: NSObject, NSXPCListenerDelegate {
    /// Exports a new ``XPCAuthentication`` and always accepts.
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        let exportedObject = XPCAuthentication()
        
        newConnection.exportedInterface = NSXPCInterface(with: XPCAuthenticationProtocol.self)
        
        newConnection.exportedObject = exportedObject
        
        newConnection.resume()
        
        return true
    }
}

let delegate = XPCAuthenticationDelegate()
let listener = NSXPCListener.service()
listener.delegate = delegate

listener.resume()
