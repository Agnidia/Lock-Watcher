//
//  MainView.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A SwiftUI view that represents the main content of the application.
struct MainView: View {
    /// Created by ``MainCoordinator`` and passed to the initializer.
    @State var viewModel: MainViewModel
    
    var body: some View {
        let _ = Self.logViewChanges()
        if viewModel.isAccessGranted {
            VStack(alignment: .leading) {
                LastThiefDetectionView()
                    .environment(viewModel.lastThiefDetectionViewModel)
                
                InfoView()
                    .environment(viewModel.infoViewModel)
            }
            .padding(viewModel.viewSettings.border)
            .frame(width: viewModel.viewSettings.window.width)
            .accessibilityIdentifier(AccessibilityID.Main.container)
        } else {
            Text("")
                .onAppear {
                    viewModel.accessGrantedBlock?()
                }
        }
    }
}

#if DEBUG
    #Preview("Main View") {
        MainView(viewModel: MainViewModel.preview)
    }
#endif
