//
//  XPCAuthentication.swift
//
//  Created on 28.03.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation
import os

/// `XPCAuthentication` manages the detection of authentication failure messages in the system log.
public final class XPCAuthentication: NSObject, XPCAuthenticationProtocol {
    private var outputPipe = Pipe()
    private var buildTask = Process()
    
    /// Runs `log show` from `date` and blocks until it exits. The reply is true when the first chunk of output
    /// holds more than one line. Known gap: later chunks are not read. Call once per instance, because the
    /// underlying process cannot be launched again.
    public func detectedAuthenticationFailedFromDate(_ date: Date, _ replyBlock: @escaping (Bool) -> Void) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "YYYY-MM-dd HH:mm:ss"
        
        buildTask.launchPath = "/usr/bin/log"
        buildTask.arguments = ["show",
                               "--predicate", "(eventMessage CONTAINS \"console domain: invalid credentials\") and (subsystem == \"com.apple.opendirectoryd\")",
                               "--style", "syslog",
                               "--start", "\(dateFormatter.string(from: date))"]
        
        os_log(.debug, "XPCAuthentication start listen from \(dateFormatter.string(from: date))")
        
        buildTask.standardOutput = outputPipe
        
        outputPipe.fileHandleForReading.waitForDataInBackgroundAndNotify()
        
        NotificationCenter.default.addObserver(forName: NSNotification.Name.NSFileHandleDataAvailable,
                                               object: outputPipe.fileHandleForReading,
                                               queue: nil)
        { [weak self] _ in
            if let output = self?.outputPipe.fileHandleForReading.availableData {
                let outputString = String(data: output, encoding: String.Encoding.utf8) ?? ""
                let lines = outputString.split(separator: "\n")
                
                let detectedAuthenticationFailed = lines.count > 1
                
                os_log(.debug, "XPCAuthentication lines \(lines)")
                
                replyBlock(detectedAuthenticationFailed)
            }
        }
        
        buildTask.launch()
        
        buildTask.waitUntilExit()
    }
}
