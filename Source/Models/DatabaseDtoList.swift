//
//  DatabaseDtoList.swift
//
//  Created on 05.07.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// Represents a list of `DatabaseDto` objects and provides functionalities for
/// managing and encoding/decoding this list for database storage purposes.
final class DatabaseDtoList: Codable, ObservableObject {
    /// Enumerates the keys used in the encoding and decoding processes.
    enum CodingKeys: String, CodingKey {
        case dtos
    }
    
    @Published var dtos: [DatabaseDto]
    
    init(dtos: [DatabaseDto]) {
        self.dtos = dtos
    }
    
    /// Appends a `DatabaseDto` object to the list.
    ///
    /// - Parameter dto: The `DatabaseDto` object to be added.
    func append(_ dto: DatabaseDto) {
        dtos.append(dto)
    }
    
    /// Encodes the list of `DatabaseDto` objects into the provided encoder.
    ///
    /// - Parameter encoder: The encoder to encode data into.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(dtos, forKey: .dtos)
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        dtos = try container.decode([DatabaseDto].self, forKey: .dtos)
    }
}

extension DatabaseDtoList {
    static var empty: DatabaseDtoList {
        DatabaseDtoList(dtos: [])
    }
}
