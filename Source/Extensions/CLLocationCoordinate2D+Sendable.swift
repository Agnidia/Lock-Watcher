//
//  CLLocationCoordinate2D+Sendable.swift
//
//  Created on 26.12.2024.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import CoreLocation

/// `@unchecked` is safe because the type is a plain value of two `Double`s with no shared state.
extension CLLocationCoordinate2D: @retroactive @unchecked Sendable {}
