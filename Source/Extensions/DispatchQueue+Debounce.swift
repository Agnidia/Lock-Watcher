//
//  DispatchQueue+Debounce.swift
//
//  Created on 08.01.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

extension DispatchQueue {
    /// Returns a function that runs `action` once `interval` has passed since its last call.
    /// Not thread-safe: call the returned function from one thread only.
    func debounce(interval: DispatchTimeInterval, action: @escaping (() -> Void)) -> () -> Void {
        var lastTask: DispatchWorkItem?
        
        return {
            lastTask?.cancel()
            
            let task = DispatchWorkItem(block: action)
            
            self.asyncAfter(deadline: DispatchTime.now() + interval, execute: task)
            
            lastTask = task
        }
    }
}
