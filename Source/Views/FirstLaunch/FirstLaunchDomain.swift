//
//  FirstLaunchDomain.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// Represents constants associated with the domain for the first launch experience in the app.
///
/// This struct conforms to the `DomainViewConstant` protocol (which presumably provides a structure for domain-specific UI constants).
/// The constants defined here pertain to the appearance and layout of the first launch screen.
struct FirstLaunchDomain: DomainViewConstant {
    var name: String = "FirstLaunchDomain"
    
    var window: CGRect = .init(origin: .zero, size: .init(width: 320, height: 220))
    
    var border: EdgeInsets = .init(top: 10, leading: 16, bottom: 10, trailing: 16)
}
