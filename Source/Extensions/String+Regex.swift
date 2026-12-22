//
//  String+Regex.swift
//
//  Created on 28.01.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

extension String {
    /// Returns the first capture group of every match: empty when nothing matches, `nil` when the pattern is invalid.
    /// The pattern must have a capture group that takes part in each match; a match without one traps.
    func matches(for regex: String) -> [String]? {
        do {
            let regex = try NSRegularExpression(pattern: regex)
            let nsString = self as NSString
            let results = regex.matches(in: self, range: NSRange(location: 0, length: nsString.length))
            
            return results.map { nsString.substring(with: $0.range(at: 1)) }
        } catch {
            print("invalid regex: \(error.localizedDescription)")
            
            return nil
        }
    }
}
