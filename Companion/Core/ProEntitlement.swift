//
//  ProEntitlement.swift
//
//  Created on 11.11.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation

/// The three App Store products that unlock Pro; any one of them is enough.
enum ProProduct {
    static let month = "com.igrsoft.LockWatcher.pro.month"
    static let year = "com.igrsoft.LockWatcher.pro.year"
    static let lifetime = "com.igrsoft.LockWatcher.pro.lifetime"
    
    /// Display order on the Pro tab.
    static let all = [month, year, lifetime]
}

/// Pure price maths for the plan cards; the store's own formatter turns the results into text, so the output follows the user's currency.
enum ProPricing {
    /// Whole percent the yearly price saves against twelve monthly payments; nil when there is no saving or a price is missing.
    static func savingsPercent(monthly: Decimal, yearly: Decimal) -> Int? {
        guard monthly > 0, yearly > 0 else { return nil }
        let twelveMonths = monthly * 12
        guard yearly < twelveMonths else { return nil }
        var ratio = (twelveMonths - yearly) / twelveMonths * 100
        var rounded = Decimal()
        NSDecimalRound(&rounded, &ratio, 0, .plain)
        return NSDecimalNumber(decimal: rounded).intValue
    }
    
    static func monthlyEquivalent(yearly: Decimal) -> Decimal? {
        yearly > 0 ? yearly / 12 : nil
    }
}

/// One owned Pro product as StoreKit reports it; plain values so `ProStatus.resolve` runs without StoreKit.
struct ProEntitlementSnapshot: Equatable {
    let productId: String
    /// Nil for the lifetime product, and when only SKHelper's cached entitlement knows the product.
    let expirationDate: Date?
    /// False after the user cancels; the subscription still runs until `expirationDate`.
    let willAutoRenew: Bool
}

/// What the Pro tab shows about the owned plan.
enum ProStatus: Equatable {
    case free
    case lifetime
    /// The date is nil when only SKHelper's cached entitlement knows the product.
    case renewing(Date?)
    case cancelled(Date?)
    
    /// Picks the longest owned plan; a subscription past its expiration date no longer counts.
    static func resolve(_ entitlements: [ProEntitlementSnapshot], now: Date) -> (productId: String?, status: ProStatus) {
        let current = entitlements.filter { ($0.expirationDate ?? .distantFuture) > now }
        for id in [ProProduct.lifetime, ProProduct.year, ProProduct.month] {
            guard let owned = current.first(where: { $0.productId == id }) else { continue }
            if id == ProProduct.lifetime {
                return (id, .lifetime)
            }
            return (id, owned.willAutoRenew ? .renewing(owned.expirationDate) : .cancelled(owned.expirationDate))
        }
        return (nil, .free)
    }
}

/// Read-only Pro state without the StoreKit surface of ``ProStore``.
@MainActor
protocol ProEntitlementProviding: AnyObject {
    /// True for any owned plan, including a cancelled one that has not expired.
    var isPro: Bool { get }
}

// MARK: - Test Info

// @test-file: CompanionTests/CompanionCoreTests.swift
