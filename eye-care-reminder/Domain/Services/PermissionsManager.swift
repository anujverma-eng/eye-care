// PermissionsManager.swift
// EyeGuardian — Accessibility Permission Handling

import Foundation
import AppKit

// MARK: - PermissionsManager

/// Checks and requests Accessibility (AX) permission.
@MainActor @Observable
final class PermissionsManager {

    // MARK: - State

    private(set) var isAccessibilityGranted: Bool = false
    private var pollingTask: Task<Void, Never>?

    // MARK: - Init

    init() {
        checkAccessibility()
    }

    // MARK: - Check Permission

    func checkAccessibility() {
        isAccessibilityGranted = AXIsProcessTrusted()
    }

    // MARK: - Request Permission

    /// Opens System Settings → Accessibility and starts polling for the grant.
    func requestAccessibility() {
        // Prompt the system trust dialog
        let key = "AXTrustedCheckOptionPrompt" as CFString
        let options = [key: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)

        // Also open System Settings directly
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Polling

    /// Polls every 2 seconds for accessibility status. Stops when granted or cancelled.
    func startPolling() {
        stopPolling()
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                self?.checkAccessibility()
                if self?.isAccessibilityGranted == true {
                    return
                }
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }
}
