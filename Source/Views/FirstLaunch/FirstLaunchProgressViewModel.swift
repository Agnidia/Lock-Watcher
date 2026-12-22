//
//  FirstLaunchProgressViewModel.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Observation
import SwiftUI

/// A view model responsible for managing the progression of animation states during the first launch of the app.
@Observable
@MainActor
final class FirstLaunchProgressViewModel {
    /// Enumeration of the positions for the animation.
    ///
    /// Each case represents a different stage in the animation and is associated with a sun icon from SF Symbols.
    enum Positions: String {
        case state0 = "sun.min"
        case state1 = "sun.min.fill"
        case state2 = "sun.max"
        case state3 = "sun.max.fill"
        
        static let allValues = [state0, state1, state2, state3]
    }
    
    private var pos: Int = .zero
    
    var position: Positions = .allValues[0]
    
    var frameSize: CGSize
    
    init(frameSize: CGSize) {
        self.frameSize = frameSize
    }
    
    private var animationTimer: Timer?
    
    /// Starts the animation sequence, transitioning through each position in the `Positions` enum.
    ///
    /// The animation will loop indefinitely, cycling through the positions at a quarter-second interval.
    /// Only ``stopAnimation()`` invalidates the timer; releasing the model or starting again leaves it running.
    func startAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.animate()
            }
        }
    }
    
    func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
    
    private func animate() {
        self.pos += 1
        var pos = pos
        if pos == Positions.allValues.count {
            pos = 0
            self.pos = pos
        }
        position = .allValues[pos]
    }
}

#if DEBUG
    extension FirstLaunchProgressViewModel {
        /// A preview instance of the view model with a default frame size.
        ///
        /// This is useful for design-time previewing in SwiftUI.
        static var preview: FirstLaunchProgressViewModel {
            .init(frameSize: CGSize(width: 300, height: 300))
        }
    }
#endif
