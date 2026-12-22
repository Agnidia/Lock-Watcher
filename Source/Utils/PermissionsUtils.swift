//
//  PermissionsUtils.swift
//
//  Created on 26.05.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import AVFoundation

/// Handles camera authorization requests.
public final class PermissionsUtils {
    /// Reports camera access, asking the user first when it is undetermined.
    ///
    /// `handler` runs synchronously when the answer is already known, and on an arbitrary queue after a
    /// prompt. An unknown future status reports `true`.
    ///
    /// - Parameter handler: Receives whether access is granted.
    class func updateCameraPermissions(completionHandler handler: @escaping Commons.BoolClosure) {
        let authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch authorizationStatus {
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { isGranted in
                handler(isGranted)
            }
        case .restricted, .denied:
            handler(false)
        case .authorized:
            handler(true)
        @unknown default:
            // Known gap: a status added by a later macOS counts as granted.
            handler(true)
        }
    }
}

// MARK: - Test Info

// @test-file: Tests/ViewModels/FirstLaunchViewModelTests.swift
