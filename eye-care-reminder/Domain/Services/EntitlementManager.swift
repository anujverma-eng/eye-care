// EntitlementManager.swift
// EyeGuardian — Pro Feature Gating via StoreKit 2

import Foundation
import StoreKit

// MARK: - EntitlementManager

/// Singleton that gates all Pro features. Listens to StoreKit 2 transactions.
@MainActor @Observable
final class EntitlementManager {

    // MARK: - Singleton

    static let shared = EntitlementManager()

    // MARK: - State

    private(set) var isPremium: Bool = false

    // MARK: - Feature Gates

    var canUseSmartMeeting: Bool    { isPremium }
    var canUseEyeExercises: Bool    { isPremium }
    var canUseAppleHealth: Bool     { isPremium }
    var canUseAdvancedStats: Bool   { isPremium }
    var canUseCustomReminders: Bool { isPremium }
    var canUseIdleDetection: Bool   { isPremium }
    var canUseScheduleMode: Bool    { isPremium }

    // MARK: - Product

    nonisolated static let productID = "com.eyeguardian.pro"

    private(set) var proProduct: Product?
    private var transactionListener: Task<Void, Never>?

    // MARK: - Init

    private init() {
        transactionListener = listenForTransactions()
        Task { await loadProducts() }
        Task { await refreshPurchaseStatus() }
    }

    // MARK: - Load Products

    func loadProducts() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            proProduct = products.first
        } catch {
            print("[EntitlementManager] Failed to load products: \(error.localizedDescription)")
        }
    }

    // MARK: - Purchase

    func purchase() async throws {
        guard let product = proProduct else { return }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            if let transaction = try? verification.payloadValue {
                await transaction.finish()
                isPremium = true
            }
        case .userCancelled:
            break
        case .pending:
            break
        @unknown default:
            break
        }
    }

    // MARK: - Restore

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshPurchaseStatus()
        } catch {
            print("[EntitlementManager] Restore failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Refresh Status

    func refreshPurchaseStatus() async {
        for await result in Transaction.currentEntitlements {
            if let transaction = try? result.payloadValue,
               transaction.productID == Self.productID {
                isPremium = true
                return
            }
        }
        isPremium = false
    }

    // MARK: - Dev Mode Unlock (for testing)

    /// Manually toggle Pro for development/testing.
    func devModeUnlock() {
        isPremium = true
    }

    func devModeLock() {
        isPremium = false
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached {
            for await result in Transaction.updates {
                if let transaction = try? result.payloadValue {
                    await transaction.finish()
                    if transaction.productID == EntitlementManager.productID {
                        await MainActor.run { [weak self] in
                            self?.isPremium = true
                        }
                    }
                }
            }
        }
    }
}
