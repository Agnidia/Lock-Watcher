//
//  DatabaseDto.swift
//
//  Created on 28.08.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// Represents a data object that is suitable for database storage.
/// This is created by transforming the `ThiefDto` into a storable format.
///
/// `id` is per instance, so a reloaded record has a new identity; equality compares date, data and path.
public final class DatabaseDto: Codable, Identifiable {
    /// Enumerates the keys used in the encoding and decoding processes.
    enum CodingKeys: String, CodingKey {
        case date
        case data
        case path
    }
    
    /// The date the object was created or the event was captured.
    var date: Date
    
    /// JPEG data of the still; empty when encoding failed.
    var data: Data
    
    /// The movie of a video record, else the still; nil when no file was written.
    var path: URL?
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(date, forKey: .date)
        try container.encode(data, forKey: .data)
        try container.encodeIfPresent(path, forKey: .path)
    }
    
    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        date = try container.decode(Date.self, forKey: .date)
        data = try container.decode(Data.self, forKey: .data)
        path = try container.decodeIfPresent(URL.self, forKey: .path)
    }
    
    #if DEBUG
        /// Builds a row from ready image data, for previews.
        init(date: Date, data: Data, path: URL? = nil) {
            self.date = date
            self.data = data
            self.path = path
        }
    #endif
    
    /// Fails when the record has no still, because history rows need image data; `path` prefers the movie.
    init?(with thiefDto: ThiefDto) {
        guard let snapshot = thiefDto.snapshot else { return nil }
        date = thiefDto.date
        data = snapshot.jpegData(quality: thiefDto.compressionFactor)
        path = thiefDto.videoURL ?? thiefDto.filePath
    }
}

extension DatabaseDto: Equatable, Hashable {
    public static func == (lhs: DatabaseDto, rhs: DatabaseDto) -> Bool {
        lhs.date == rhs.date &&
        lhs.data == rhs.data &&
        lhs.path == rhs.path
    }
    
    /// Checks if one `DatabaseDto` is older than the other based on the date.
    public static func < (lhs: DatabaseDto, rhs: DatabaseDto) -> Bool {
        lhs.date < rhs.date
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(date)
        hasher.combine(data)
    }
}
