//
//  FirstLaunchProgressView.swift
//
//  Created on 04.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A SwiftUI view that presents an animated progress indicator for the first launch experience.
struct FirstLaunchProgressView: View {
    @Environment(FirstLaunchProgressViewModel.self) var viewModel
    
    var body: some View {
        Label("", systemImage: viewModel.position.rawValue)
            .onAppear(perform: viewModel.startAnimation)
            .font(.system(size: viewModel.frameSize.height * 0.75))
            .frame(width: viewModel.frameSize.width, height: viewModel.frameSize.height, alignment: .center)
    }
}

#if DEBUG
    #Preview("Progress View") {
        FirstLaunchProgressView()
            .environment(FirstLaunchProgressViewModel.preview)
    }
#endif
