//
//  DatabaseManager.swift
//
//  Created on 28.08.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Combine
import EasyStash
import Foundation

/// Defines the contract for a database manager with observable latest images.
protocol DatabaseManagerProtocol: ObservableObject {
    /// Appends a record, trims to the configured history length and returns the list. A record without
    /// a still is not stored.
    func send(_ thiefDto: ThiefDto) -> DatabaseDtoList
    /// Deletes the records that share the date of `dto` and returns the remaining list.
    func remove(_ dto: DatabaseDto) -> DatabaseDtoList
    /// Empties the history; captured files on disk stay.
    func cleanAll()
    /// The stored records, oldest first.
    var latestImages: [DatabaseDto] { get }
    /// Emits the current list on subscription and each later one.
    var latestImagesPublisher: Published<[DatabaseDto]>.Publisher { get }
}

/// Keeps the incident history with EasyStash in Application Support and publishes it.
///
/// The records, image data included, are not encrypted. A failed save is only printed, and nothing
/// persists when the storage cannot be created. Not thread-safe: reads, writes and publishing happen
/// on the caller's thread.
final class DatabaseManager: DatabaseManagerProtocol {
    // MARK: - Dependency injection
    
    private var settings: AppSettingsProtocol
    
    private let logger: LogProtocol
    
    // MARK: - Variables
    
    private let kImagesKey = "images"
    
    private var storage: Storage?
    
    @Published private(set) var latestImages: [DatabaseDto] = .init()
    
    // MARK: - Combine
    
    var latestImagesPublisher: Published<[DatabaseDto]>.Publisher {
        $latestImages
    }
    
    // MARK: - initialiser
    
    init(settings: AppSettingsProtocol, logger: LogProtocol = Log(category: .database)) {
        self.settings = settings
        self.logger = logger
        
        var options = Options()
        options.folder = "Thiefs"
        
        storage = try? Storage(options: options)
        
        latestImages.append(contentsOf: readImages().dtos)
    }
    
    // MARK: - public
    
    /// Stores the thief incident information in the storage and updates the `latestImages`.
    func send(_ thiefDto: ThiefDto) -> DatabaseDtoList {
        let images = readImages()
        
        guard let dto = DatabaseDto(with: thiefDto) else {
            logger.error("Record has no still image; not stored in history")
            return images
        }
        
        images.append(dto)
        images.dtos = images.dtos.suffix(settings.options.keepLastActionsCount)
        
        do {
            try storage?.save(object: images, forKey: kImagesKey)
        } catch {
            print(error)
            return images
        }
        
        latestImages = images.dtos
        
        return images
    }
    
    /// Removes a specific incident from the storage and updates the `latestImages`.
    func remove(_ dto: DatabaseDto) -> DatabaseDtoList {
        let images = readImages()
        
        images.dtos.removeAll { $0.date == dto.date }
        
        do {
            try storage?.save(object: images, forKey: kImagesKey)
        } catch {
            print(error)
        }
        
        latestImages = images.dtos
        
        return images
    }
    
    /// Removes all incidents from the storage and updates the `latestImages`.
    func cleanAll() {
        let emptyList = DatabaseDtoList(dtos: [])
        
        do {
            try storage?.save(object: emptyList, forKey: kImagesKey)
        } catch {
            print(error)
        }
        
        latestImages = []
    }
    
    // MARK: - private
    
    private func readImages() -> DatabaseDtoList {
        var images = DatabaseDtoList(dtos: .init())
        do {
            if let imgs = try storage?.load(forKey: kImagesKey, as: DatabaseDtoList.self) {
                images = imgs
            }
        } catch {
            print("images is empty")
        }
        
        return images
    }
}

#if DEBUG
    import AppKit
    
    /// A mock version of `DatabaseManager` for previews, filled with the preview persons from the asset catalog.
    final class DatabaseManagerPreview: DatabaseManagerProtocol {
        init(personCount: Int = 6) {
            let now = Date()
            latestImages = (0 ..< personCount).compactMap { index in
                guard let tiff = NSImage(named: PreviewPersons.assetName(index))?.tiffRepresentation,
                      let jpeg = NSBitmapImageRep(data: tiff)?.representation(using: .jpeg, properties: [.compressionFactor: 0.8])
                else { return nil }
                return DatabaseDto(date: now.addingTimeInterval(-Double(index) * 1800), data: jpeg)
            }
        }
        
        func send(_ thiefDto: ThiefDto) -> DatabaseDtoList {
            .empty
        }
        
        func remove(_ dto: DatabaseDto) -> DatabaseDtoList {
            .empty
        }
        
        func cleanAll() {}
        
        @Published private(set) var latestImages: [DatabaseDto]
        
        var latestImagesPublisher: Published<[DatabaseDto]>.Publisher {
            $latestImages
        }
    }
#endif
