//
//  MainDomain.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// Represents the main domain's configuration settings for the view.
struct MainDomain: DomainViewConstant {
    var name: String = "MainDomain"
    
    var window: CGRect = .init(origin: .zero, size: .init(width: 340, height: CGFloat.infinity))
    
    var border: EdgeInsets = .init(top: 10, leading: 16, bottom: 10, trailing: 16)
}
