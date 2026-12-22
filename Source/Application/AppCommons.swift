//
//  AppCommons.swift
//
//  Created on 23.08.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// Contains commonly used closure types to promote consistency throughout the code.
enum Commons {
    typealias EmptyClosure = () -> Void
    
    typealias BoolClosure = @Sendable (Bool) -> Void
    
    typealias StringClosure = @Sendable (String) -> Void
    
    typealias ThiefClosure = @Sendable (ThiefDto) -> Void
    
    typealias TriggerClosure = @Sendable (TriggerType) -> Void
}

/// Describes the different states a SwiftUI View can be in.
enum StateMode: Int, CaseIterable {
    case idle
    
    case anonymous
    
    case authorised
    
    case progress
    
    case success
    
    case fault
    
    static var allCases: [StateMode] {
        [.idle, .anonymous, .authorised, .progress, .success, .fault]
    }
}
