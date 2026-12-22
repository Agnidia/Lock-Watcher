//
//  Date+Formatter.swift
//
//  Created on 03.09.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

extension Date {
    /// A custom date formatter tailored for the application's specific needs.
    /// This formatter provides both a short date and time representation.
    /// Fixed to English and GMT because the string also identifies a record's local notification, so it must
    /// not follow the user's settings. It has minute precision: records within one minute format alike.
    ///
    /// - Returns: A `DateFormatter` instance with the application's default date and time styles.
    static let defaultFormat: DateFormatter = {
        let formatter = DateFormatter()
        
        formatter.dateStyle = .short
        
        formatter.timeStyle = .short
        
        formatter.locale = .init(identifier: "en")
        formatter.timeZone = .gmt
        
        return formatter
    }()
}
