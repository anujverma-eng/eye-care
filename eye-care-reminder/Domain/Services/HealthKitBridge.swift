// HealthKitBridge.swift
// EyeGuardian — Apple Health Integration [PRO]

import Foundation
// Note: HealthKit is only available on macOS 13+ with the HealthKit entitlement
// Import conditionally to allow building without the entitlement
#if canImport(HealthKit)
import HealthKit
#endif

// MARK: - HealthKitBridge

/// Writes break and exercise sessions to Apple Health as mindful sessions.
@MainActor
final class HealthKitBridge {

    #if canImport(HealthKit)
    private let healthStore = HKHealthStore()
    #endif

    private(set) var isAuthorized: Bool = false

    // MARK: - Authorization

    func requestAuthorization() async {
        guard EntitlementManager.shared.canUseAppleHealth else { return }

        #if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable() else { return }

        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return }

        do {
            try await healthStore.requestAuthorization(toShare: [mindfulType], read: [])
            isAuthorized = true
        } catch {
            print("[HealthKitBridge] Authorization failed: \(error.localizedDescription)")
        }
        #endif
    }

    // MARK: - Log Break

    func logBreak(duration: TimeInterval) async {
        guard EntitlementManager.shared.canUseAppleHealth, isAuthorized else { return }

        #if canImport(HealthKit)
        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return }

        let endDate = Date.now
        let startDate = endDate.addingTimeInterval(-duration)

        let sample = HKCategorySample(
            type: mindfulType,
            value: HKCategoryValue.notApplicable.rawValue,
            start: startDate,
            end: endDate,
            metadata: ["EyeGuardianBreak": true]
        )

        do {
            try await healthStore.save(sample)
        } catch {
            print("[HealthKitBridge] Failed to log break: \(error.localizedDescription)")
        }
        #endif
    }

    // MARK: - Log Exercise

    func logExercise(duration: TimeInterval) async {
        guard EntitlementManager.shared.canUseAppleHealth, isAuthorized else { return }

        #if canImport(HealthKit)
        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return }

        let endDate = Date.now
        let startDate = endDate.addingTimeInterval(-duration)

        let sample = HKCategorySample(
            type: mindfulType,
            value: HKCategoryValue.notApplicable.rawValue,
            start: startDate,
            end: endDate,
            metadata: ["EyeGuardianExercise": true]
        )

        do {
            try await healthStore.save(sample)
        } catch {
            print("[HealthKitBridge] Failed to log exercise: \(error.localizedDescription)")
        }
        #endif
    }
}
