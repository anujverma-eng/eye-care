// StoreKitManager.swift
// EyeGuardian — StoreKit 2 Purchase Management [PRO]

import Foundation
import StoreKit

// MARK: - StoreKitManager

/// Handles StoreKit 2 product loading, purchases, and restoration.
/// Works in conjunction with `EntitlementManager` for state management.
@MainActor @Observable
final class StoreKitManager {

    // MARK: - State

    private(set) var products: [Product] = []
    private(set) var isLoading: Bool = false
    private(set) var errorMessage: String?

    // MARK: - Load Products

    func loadProducts() async {
        isLoading = true
        errorMessage = nil

        do {
            products = try await Product.products(for: [EntitlementManager.productID])
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Pro Product

    var proProduct: Product? {
        products.first { $0.id == EntitlementManager.productID }
    }
}
