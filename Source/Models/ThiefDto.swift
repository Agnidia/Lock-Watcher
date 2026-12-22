//
//  ThiefDto.swift
//
//  Created on 28.03.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import CoreLocation
import Foundation

/// The trigger types available in the application; the cases live in `Shared/Push/AlertTriggerCases.swift` because the push payload carries their raw values.
public typealias TriggerType = AlertTrigger

extension TriggerType {
    /// Provides a localized name for each trigger type.
    var name: String {
        NSLocalizedString("TriggerType_\(rawValue)", comment: "")
    }
}

/// Represents a data object that captures information during a trigger action.
/// This object might be used when there's suspicion of unauthorized access or other security breaches.
public final class ThiefDto: Equatable, Sendable {
    /// Records are equal when their dates match; no other field is compared.
    public static func == (lhs: ThiefDto, rhs: ThiefDto) -> Bool {
        lhs.date == rhs.date
    }
    
    /// The current coordinate of the device when the trigger action occurred.
    let coordinate: CLLocationCoordinate2D?
    
    /// The IP address of the session when the trigger action occurred.
    let ipAddress: String?
    
    /// The trace route of the session during the trigger action.
    /// Trace route provides a sequence of routes that network packets take when moving between source and destination.
    let traceRoute: String?
    
    let triggerType: TriggerType
    
    let snapshot: NSImage?
    
    /// The file location where the image is stored; for a video record this is the poster still.
    let filePath: URL?
    
    /// The recorded movie, when the output type is video.
    let videoURL: URL?
    
    /// The JPEG compression factor used when encoding this snapshot (0.0–1.0).
    let compressionFactor: CGFloat
    
    let date: Date
    
    init(triggerType: TriggerType, coordinate: CLLocationCoordinate2D? = nil, ipAddress: String? = nil, traceRoute: String? = nil, snapshot: NSImage? = nil, filePath: URL? = nil, videoURL: URL? = nil, compressionFactor: CGFloat = SnapshotQuality.high.compressionFactor, date: Date = .init()) {
        self.coordinate = coordinate
        self.ipAddress = ipAddress
        self.traceRoute = traceRoute
        self.triggerType = triggerType
        self.snapshot = snapshot
        self.filePath = filePath
        self.videoURL = videoURL
        self.compressionFactor = compressionFactor
        self.date = date
    }
    
    /// The record's local files, or nil when nothing was stored.
    var media: CaptureMedia? {
        if let videoURL {
            return .video(movie: videoURL, poster: filePath)
        }
        return filePath.map { .photo(still: $0) }
    }
    
    /// Coordinate, IP address and trace route, one item per line, for stamping onto an uploaded image.
    /// The result is personal data: keep it out of logs.
    func description() -> String {
        var objects = [String]()
        
        if let coordinate {
            var info = String(describing: coordinate)
            
            if let coordinatesItems = info.matches(for: "\\((.*?)\\)"), let coordinates = coordinatesItems.first  {
                info = coordinates
            }
            objects.append(info)
        }
        
        if let ipAddress {
            objects.append("ip: \(ipAddress)")
        }
        
        if let traceRoute {
            objects.append(traceRoute)
        }
        
        return objects.joined(separator: "\n")
    }
}

// MARK: - Test Info

// @test-file: Tests/Models/ThiefDtoTest.swift
