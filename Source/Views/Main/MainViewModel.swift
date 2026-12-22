//
//  MainViewModel.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Observation
import SwiftUI

/// A view model for the main screen, handling business logic and data retrieval for its corresponding view.
@Observable
@MainActor
final class MainViewModel: DomainViewConstantProtocol {
    // MARK: - DomainViewConstantProtocol
    
    var viewSettings: MainDomain = .init()
    
    typealias DomainViewConstant = MainDomain
    
    // MARK: - Types
    
    typealias SettingsTriggerWatchBlock = Commons.TriggerClosure
    
    // MARK: - Dependency injection
    
    var thiefManager: ThiefManagerProtocol
    
    var databaseManager: any DatabaseManagerProtocol
    
    // MARK: - Variables
    
    let lastThiefDetectionViewModel: LastThiefDetectionViewModel
    let infoViewModel: InfoViewModel
    
    var isAccessGranted = true
    
    /// Called when the view appears while ``isAccessGranted`` is false.
    /// Ignored by observation as it's a callback infrastructure.
    @ObservationIgnored
    var accessGrantedBlock: Commons.EmptyClosure?
    
    // MARK: - Initializer
    
    /// `isInfoExtended` is not used; ``InfoView`` holds the expansion state.
    init(thiefManager: ThiefManagerProtocol, isInfoExtended: Bool = true) {
        self.thiefManager = thiefManager
        databaseManager = thiefManager.databaseManager
        lastThiefDetectionViewModel = .init(databaseManager: thiefManager.databaseManager)
        infoViewModel = .init(thiefManager: thiefManager)
    }
}

#if DEBUG
    extension MainViewModel {
        static var preview: MainViewModel {
            .init(thiefManager: ThiefManagerPreview())
        }
    }
#endif
