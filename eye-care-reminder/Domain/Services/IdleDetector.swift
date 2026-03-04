// IdleDetector.swift
// EyeGuardian — Idle / Away Detection [PRO]

import Foundation
import CoreGraphics

// MARK: - IdleDetector

/// Detects user inactivity and pauses timers after a configurable threshold.
@MainActor @Observable
final class IdleDetector {

    // MARK: - State

    private(set) var isIdle: Bool = false
    var thresholdSeconds: Int = 120  // default 2 minutes

    // MARK: - Private

    private var pollingTask: Task<Void, Never>?

    // MARK: - Delegate Callback

    var onIdleStateChanged: ((Bool) -> Void)?

    // MARK: - Start / Stop

    func start() {
        guard EntitlementManager.shared.canUseIdleDetection else { return }
        stop()
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(30))
                guard !Task.isCancelled, let self else { return }
                self.checkIdleState()
            }
        }
    }

    func stop() {
        pollingTask?.cancel()
        pollingTask = nil
        isIdle = false
    }

    // MARK: - Check

    private func checkIdleState() {
        let idleTime = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: CGEventType(rawValue: ~0)!
        )

        let wasIdle = isIdle
        isIdle = idleTime >= Double(thresholdSeconds)

        if isIdle != wasIdle {
            onIdleStateChanged?(isIdle)
        }
    }
}
