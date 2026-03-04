// PermissionsManager.swift
// EyeGuardian – Domain/Services

import AppKit
import UserNotifications

// MARK: - PermissionsManager

/// Checks and requests system permissions required by EyeGuardian.
/// - Accessibility (AXIsProcessTrusted): needed for .screenSaver-level overlays.
/// - Notifications: optional push/banner alerts.
@MainActor @Observable
final class PermissionsManager {

    // MARK: - Published State

    var isAccessibilityGranted: Bool = false
    var isNotificationGranted: Bool = false

    // MARK: - Polling

    private var pollingTask: Task<Void, Never>?

    // MARK: - Accessibility

    /// Returns current AX trust status (non-prompting check).
    func checkAccessibility() {
        isAccessibilityGranted = AXIsProcessTrusted()
    }

    /// Opens System Settings → Privacy → Accessibility and prompts for trust.
    func requestAccessibility() {
        // The key is "AXTrustedCheckOptionPrompt" — using the string directly
        // avoids Swift 6 concurrency issues with the global CFString variable.
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        // Start polling for the user to flip the toggle
        startPolling()
    }

    /// Opens the Accessibility pane directly.
    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
        startPolling()
    }

    // MARK: - Notifications

    func checkNotifications() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        isNotificationGranted = settings.authorizationStatus == .authorized
    }

    func requestNotifications() async {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            isNotificationGranted = granted
        } catch {
            isNotificationGranted = false
        }
    }

    // MARK: - Polling for Accessibility Changes

    func startPolling() {
        pollingTask?.cancel()
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                self?.checkAccessibility()
                if self?.isAccessibilityGranted == true {
                    return // Stop polling once granted
                }
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }
}
