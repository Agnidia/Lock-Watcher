//
//  MacOSLockDetectManager.swift
//
//  Created on 26.12.2024.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Combine
import CoreGraphics
import Foundation

/// Source of the session's lock state. It is sampled repeatedly, not only on change, so subscribers
/// detect transitions themselves and can use each value as a clock tick.
protocol MacOSLockDetectorProtocol {
    /// Sends `true` while the session is locked, repeating an unchanged value on every sample.
    var isLockedPublisher: PassthroughSubject<Bool, Never> { get }
}

/// Samples the session dictionary on a repeating timer; an unreadable dictionary reads as unlocked.
///
/// Create it on the main thread: the timer runs on the creating thread's run loop, and subscribers
/// are main-actor isolated. `@unchecked Sendable` because `timer` is written only in `init` and `deinit`.
final class MacOSLockDetector: MacOSLockDetectorProtocol, @unchecked Sendable {
    let isLockedPublisher = PassthroughSubject<Bool, Never>()
    
    private var timer: Timer?
    
    init() {
        startTimer()
    }
    
    deinit {
        stopTimer()
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true, block: checkLock)
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @Sendable
    private func checkLock(_ timer: Timer) {
        isLockedPublisher.send(isSystemLocked())
    }
    
    /// Checks whether the macOS session is locked.
    /// - Returns: `true` if the session is locked, otherwise `false`.
    private func isSystemLocked() -> Bool {
        guard let sessionInfo = CGSessionCopyCurrentDictionary() as? [String: Any] else {
            return false
        }
        
        return sessionInfo["CGSSessionScreenIsLocked"] as? Bool ?? false
    }
}
