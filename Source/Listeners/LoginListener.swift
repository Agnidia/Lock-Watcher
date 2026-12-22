//
//  LoginListener.swift
//
//  Created on 28.09.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Cocoa
import Combine

/// Emits `.logedIn` after the lock detector reports an unlocked session that follows a locked one.
/// Each later unlocked sample yields again until the listener is stopped or replaced.
///
/// This class is `@MainActor` isolated through `BaseListenerProtocol` conformance,
/// ensuring all state mutations occur on the main thread.
final class LoginListener: BaseListenerProtocol {
    // MARK: - Dependency Injection
    
    private let logger: LogProtocol
    
    private let lockDetector: MacOSLockDetectorProtocol
    
    // MARK: - Public Properties
    
    private(set) var isRunning: Bool = false
    
    // MARK: - Private Properties
    
    /// Set by any locked sample and cleared only by cleanup, not by an unlock.
    private var wasLocked = false
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    private var continuation: AsyncStream<ListenerEvent>.Continuation?
    
    private var debounceTask: Task<Void, Never>?
    
    // MARK: - Initializer
    
    init(logger: LogProtocol = Log(category: .loginListener), lockDetector: MacOSLockDetectorProtocol) {
        self.logger = logger
        self.lockDetector = lockDetector
    }
    
    // MARK: - Public Methods
    
    /// Starts monitoring the login state.
    /// - Returns: An AsyncStream that emits events when login is detected.
    func start() -> AsyncStream<ListenerEvent> {
        logger.debug("LoginListener Started")
        
        return AsyncStream { continuation in
            self.continuation = continuation
            self.isRunning = true
            
            self.lockDetector.isLockedPublisher
                .sink(receiveValue: self.handleLockState)
                .store(in: &self.cancellables)
            
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor in
                    self?.cleanup()
                }
            }
        }
    }
    
    func stop() {
        logger.debug("LoginListener Stopped")
        continuation?.finish()
        cleanup()
    }
    
    // MARK: - Private Methods
    
    private func cleanup() {
        isRunning = false
        continuation = nil
        wasLocked = false
        debounceTask?.cancel()
        debounceTask = nil
        cancellables.removeAll()
    }
    
    /// Handles changes in the lock state provided by the `lockDetector`.
    /// - Parameter isLocked: A Boolean indicating whether the system is locked.
    private func handleLockState(_ isLocked: Bool) {
        if isLocked {
            wasLocked = true
        } else if wasLocked {
            scheduleTrigger()
        }
    }
    
    /// Restarts the debounce, so only the last call inside the window yields.
    private func scheduleTrigger() {
        debounceTask?.cancel()
        debounceTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            trigger()
        }
    }
    
    /// Debounced function to trigger the login listener event.
    private func trigger() {
        continuation?.yield((.onLoginListener, .logedIn))
    }
}
