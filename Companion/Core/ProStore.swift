//
//  ProStore.swift
//
//  Created on 11.11.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation
import OSLog
import SKHelperCore
import StoreKit

/// What a plan card shows; plain text so previews and DEBUG fixtures need no StoreKit product.
struct ProPlan: Identifiable, Equatable {
    enum Kind { case year, month, lifetime }
    
    let id: String
    let kind: Kind
    let title: String
    let price: String
    /// Yearly only: the same price spread over twelve months, already formatted.
    let monthlyEquivalent: String?
    /// Yearly only: whole percent saved against twelve monthly payments.
    let savingsPercent: Int?
}

/// What the restore link reports once `AppStore.sync()` has finished.
enum ProRestoreResult: Equatable {
    case restored
    case notFound
    case failed
}

/// Pro status on top of SKHelper.
///
/// `SKHelperProduct.hasEntitlement` is a plain property that SwiftUI cannot observe, so `status` is recomputed after every event that can change it.
@MainActor
@Observable
final class ProStore: ProEntitlementProviding {
    private(set) var status: ProStatus
    var isPro: Bool {
        status != .free
    }
    
    /// The Pro product the user owns, preferring the longest one; nil when free.
    private(set) var activeProductId: String?
    /// In `ProProduct.all` order; empty until the App Store answers.
    private(set) var products: [SKHelperProduct] = []
    /// The cards in display order, yearly first, unlike ``products``.
    private(set) var plans: [ProPlan] = []
    var selectedPlanID = ProProduct.year
    /// Turns false when products arrive or after a timeout, so the view can offer a retry.
    private(set) var isLoadingProducts: Bool
    private(set) var isPurchasing = false
    /// True after a purchase that failed; a cancelled or pending purchase is not a failure.
    private(set) var purchaseFailed = false
    private(set) var isRestoring = false
    /// Nil until a restore finishes, and again after the view has shown the message.
    private(set) var restoreResult: ProRestoreResult?
    
    /// nil in a fixture store, which turns every StoreKit operation into a no-op.
    @ObservationIgnored private let helper: SKHelper?
    /// Several refreshes overlap after a purchase (SKHelper, StoreKit updates, scene activation); only the newest may write.
    @ObservationIgnored private var refreshGeneration = 0
    @ObservationIgnored private var updateListeners: [Task<Void, Never>] = []
    
    private static let log = Logger(subsystem: "com.igrsoft.Lock-Watcher.companion", category: "Pro")
    
    /// `fixtureIsPro` skips StoreKit completely for DEBUG screenshot states; `fixtureStatus` and `fixturePlans` apply only with it.
    init(fixtureIsPro: Bool? = nil, fixtureStatus: ProStatus? = nil, fixturePlans: [ProPlan] = []) {
        guard let fixtureIsPro else {
            status = .free
            isLoadingProducts = true
            helper = SKHelper()
            listenForChanges()
            return
        }
        let status = fixtureStatus ?? (fixtureIsPro ? .renewing(Date(timeIntervalSinceNow: 365 * 24 * 60 * 60)) : .free)
        self.status = status
        activeProductId = switch status {
        case .free: nil
        case .lifetime: ProProduct.lifetime
        case .renewing, .cancelled: ProProduct.year
        }
        plans = fixturePlans
        isLoadingProducts = false
        helper = nil
    }
    
    /// Falls back to the first plan when ``selectedPlanID`` matches none.
    var selectedPlan: ProPlan? {
        plans.first { $0.id == selectedPlanID } ?? plans.first
    }
    
    /// Does nothing without a loaded product or while a purchase runs.
    /// A success shows the paid plan at once and makes any older refresh still in flight discard its result.
    func purchaseSelectedPlan() async {
        guard let helper, !isPurchasing,
              let item = products.first(where: { $0.id == selectedPlan?.id })
        else { return }
        isPurchasing = true
        purchaseFailed = false
        let (transaction, state) = await helper.purchase(item.product)
        isPurchasing = false
        switch state {
        case .failed, .failedVerification, .error, .userCannotMakePayments:
            purchaseFailed = true
        default:
            break
        }
        if state == .purchased, let transaction {
            // Shown before any await, so the paid card appears as the purchase sheet closes.
            apply(ProStatus.resolve([ProEntitlementSnapshot(productId: transaction.productID, expirationDate: transaction.expirationDate,
                                                            willAutoRenew: true)], now: Date()))
            refreshGeneration += 1
        }
        await refresh(including: state == .purchased ? transaction : nil, trigger: "purchase")
    }
    
    /// StoreKit testing posts the new renewal info only after the Manage sheet has closed, so a second read follows the first.
    func refreshAfterManaging() async {
        await refresh(trigger: "manage")
        try? await Task.sleep(for: .seconds(2))
        await refresh(trigger: "manage-recheck")
    }
    
    /// A signed-in Apple ID that bought Pro on another device gets it back.
    ///
    /// Restoring never turns renewal back on: a cancelled subscription comes back as cancelled.
    /// A dismissed sign-in prompt is the user's choice, so it reports nothing.
    func restore() async {
        guard helper != nil, !isRestoring else { return }
        isRestoring = true
        restoreResult = nil
        defer { isRestoring = false }
        do {
            try await AppStore.sync()
        } catch StoreKitError.userCancelled {
            return
        } catch {
            Self.log.notice("restore failed: \(String(describing: error), privacy: .public)")
            restoreResult = .failed
            return
        }
        await refresh(trigger: "restore")
        restoreResult = isPro ? .restored : .notFound
    }
    
    func clearRestoreResult() {
        restoreResult = nil
    }
    
    /// Asks the App Store for the prices again after a failed load.
    func retryLoadingProducts() async {
        guard let helper else { return }
        isLoadingProducts = true
        _ = await helper.requestProducts(force: true)
        await refresh()
        isLoadingProducts = false
    }
    
    /// Re-reads the owned products; every activation calls this because a subscription can lapse while the app is closed.
    ///
    /// Reads `Transaction.currentEntitlements` itself instead of `SKHelper.isPurchased`: for subscriptions SKHelper also checks the
    /// group status, which lags right after a purchase and then reports the new subscription as not owned.
    /// `purchase` is the transaction a purchase just returned, counted in case the entitlements have not caught up yet.
    func refresh(including purchase: Transaction? = nil, trigger: StaticString = "activate") async {
        guard let helper else { return }
        refreshGeneration += 1
        let generation = refreshGeneration
        products = ProProduct.all.compactMap { id in helper.products.first { $0.id == id } }
        plans = Self.makePlans(from: products)
        if !products.isEmpty {
            isLoadingProducts = false
        }
        var transactions: [Transaction] = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                transactions.append(transaction)
            }
        }
        if let purchase, !transactions.contains(where: { $0.id == purchase.id }) {
            transactions.append(purchase)
        }
        var snapshots: [ProEntitlementSnapshot] = []
        for transaction in transactions
            where ProProduct.all.contains(transaction.productID) && transaction.revocationDate == nil && !transaction.isUpgraded
        {
            await snapshots.append(Self.snapshot(of: transaction))
        }
        // SKHelper documents that `currentEntitlements` sometimes comes back empty; its cached flag covers that case.
        // The flag is read directly: `helper.isPurchased` would rerun the lagging group check and clear the cache.
        if snapshots.isEmpty {
            for item in helper.products where item.hasEntitlement && ProProduct.all.contains(item.id) {
                snapshots.append(ProEntitlementSnapshot(productId: item.id, expirationDate: nil, willAutoRenew: true))
            }
        }
        let resolved = ProStatus.resolve(snapshots, now: Date())
        guard generation == refreshGeneration else {
            Self.log.notice("refresh \(generation) (\(trigger)) dropped as stale")
            return
        }
        Self.log.notice("refresh \(generation) (\(trigger)): \(snapshots.count) entitlements, status \(String(describing: resolved.status), privacy: .public)")
        apply(resolved)
    }
    
    private func apply(_ resolved: (productId: String?, status: ProStatus)) {
        activeProductId = resolved.productId
        status = resolved.status
    }
    
    /// An unreadable renewal info counts as renewing, the App Store default for a new subscription.
    private static func snapshot(of transaction: Transaction) async -> ProEntitlementSnapshot {
        var willAutoRenew = true
        if transaction.productType == .autoRenewable,
           let status = await transaction.subscriptionStatus,
           case .verified(let renewal) = status.renewalInfo
        {
            willAutoRenew = renewal.willAutoRenew
        }
        return ProEntitlementSnapshot(productId: transaction.productID, expirationDate: transaction.expirationDate,
                                      willAutoRenew: willAutoRenew)
    }
    
    /// Yearly first because it is the preselected, best-value plan.
    private static func makePlans(from products: [SKHelperProduct]) -> [ProPlan] {
        let monthly = products.first { $0.id == ProProduct.month }?.product
        let ordered = [ProProduct.year, ProProduct.month, ProProduct.lifetime]
        return ordered.compactMap { id in
            guard let product = products.first(where: { $0.id == id })?.product else { return nil }
            switch id {
            case ProProduct.year:
                let equivalent = ProPricing.monthlyEquivalent(yearly: product.price).map { product.priceFormatStyle.format($0) }
                let savings = monthly.flatMap { ProPricing.savingsPercent(monthly: $0.price, yearly: product.price) }
                return ProPlan(id: id, kind: .year, title: product.displayName, price: product.displayPrice,
                               monthlyEquivalent: equivalent, savingsPercent: savings)
            case ProProduct.month:
                return ProPlan(id: id, kind: .month, title: product.displayName, price: product.displayPrice,
                               monthlyEquivalent: nil, savingsPercent: nil)
            default:
                return ProPlan(id: id, kind: .lifetime, title: product.displayName, price: product.displayPrice,
                               monthlyEquivalent: nil, savingsPercent: nil)
            }
        }
    }
    
    private func listenForChanges() {
        guard let helper else { return }
        helper.productsAvailable.append { [weak self] _ in
            Task { @MainActor in await self?.refresh() }
        }
        // Own loops instead of SKHelper's callbacks: its status loop stops for good on the first unreadable payload.
        // StoreKit hands every update to every listener, so SKHelper still finishes the transactions.
        updateListeners = [
            Task { [weak self] in
                for await _ in Transaction.updates {
                    await self?.refresh(trigger: "transaction")
                }
            },
            Task { [weak self] in
                for await _ in Product.SubscriptionInfo.Status.updates {
                    await self?.refresh(trigger: "status")
                }
            }
        ]
        Task {
            // Tells an Xcode StoreKit-testing session from the App Store sandbox; the device keeps the Xcode one after a run from Xcode.
            if case .verified(let app) = try? await AppTransaction.shared {
                Self.log.notice("StoreKit environment: \(app.environment.rawValue, privacy: .public)")
            }
            await refresh(trigger: "launch")
        }
        // Without an answer in this time the prices count as unavailable and the view offers a retry instead of a placeholder.
        Task {
            try? await Task.sleep(for: .seconds(6))
            isLoadingProducts = false
        }
    }
}

// MARK: - Test Info

// @test-file: CompanionTests/CompanionCoreTests.swift
