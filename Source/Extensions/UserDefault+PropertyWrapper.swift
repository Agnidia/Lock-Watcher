//
//  UserDefault+PropertyWrapper.swift
//
//  Created on 29.08.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Combine
import Foundation

/// Stores a Codable value as JSON data in UserDefaults on every set, and decodes it on every get.
@propertyWrapper
struct UserDefault<T: Codable> {
    let key: String
    let defaultValue: T
    
    private let userDefaults: UserDefaults
    
    /// `userDefaults` is the app's own suite by default, not `.standard`.
    init(_ key: String, defaultValue: T, userDefaults: UserDefaults = UserDefaults(suiteName: Secrets.userDefaultsId)!) {
        self.key = key
        self.defaultValue = defaultValue
        
        self.userDefaults = userDefaults
    }
    
    /// A value that cannot be decoded reads as `defaultValue`; encode and decode errors are only printed.
    var wrappedValue: T {
        get {
            if let data = userDefaults.object(forKey: key) as? Data {
                do {
                    return try JSONDecoder().decode(T.self, from: data)
                } catch {
                    print(error)
                    return defaultValue
                }
            } else if let object = userDefaults.object(forKey: key) as? T {
                return object
            } else {
                return defaultValue
            }
        }
        set {
            do {
                let encoded = try JSONEncoder().encode(newValue)
                userDefaults.set(encoded, forKey: key)
            } catch {
                print(error)
            }
        }
    }
}
