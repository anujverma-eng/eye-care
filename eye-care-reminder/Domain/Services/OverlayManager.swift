// OverlayManager.swift
// EyeGuardian – Domain/Services

import AppKit
import SwiftUI

// MARK: - OverlayManager

/// Creates and manages `.screenSaver`-level NSWindows that cover all screens.
/// Hosts SwiftUI overlay views (Warning / Blackout / Blink) via `NSHostingView`.
@MainActor @Observable
final class OverlayManager {

    // MARK: - State

    private(set) var isShowingOverlay: Bool = false
    private var overlayWindows: [NSWindow] = []
    private var blinkWindow: NSWindow?
    nonisolated(unsafe) private var screenObserver: Any?

    // MARK: - Init

    init() {
        observeScreenChanges()
    }

    // MARK: - Break Overlays

    /// Shows the warning overlay (5-second pre-break) on all screens.
    func showWarning(
        secondsRemaining: Int,
        snoozeOptions: [Int],
        onSnooze: @escaping (Int) -> Void
    ) {
        let content = WarningOverlayView(
            secondsRemaining: secondsRemaining,
            snoozeOptions: snoozeOptions,
            onSnooze: onSnooze
        )
        showOverlay(with: content)
    }

    /// Shows the blackout overlay (break enforcement) on all screens.
    func showBlackout(
        secondsRemaining: Int,
        breakDuration: Int,
        useBlackout: Bool
    ) {
        let content = BlackoutOverlayView(
            secondsRemaining: secondsRemaining,
            breakDuration: breakDuration,
            useBlackout: useBlackout
        )
        showOverlay(with: content)
    }

    /// Updates the countdown on existing overlay windows.
    func updateOverlay<Content: View>(with content: Content) {
        for window in overlayWindows {
            window.contentView = NSHostingView(rootView: content)
        }
    }

    /// Dismisses all overlay windows with a fade-out.
    func dismiss() {
        for window in overlayWindows {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.3
                window.animator().alphaValue = 0
            } completionHandler: { [weak window] in
                window?.orderOut(nil)
                window?.alphaValue = 1
            }
        }
        overlayWindows.removeAll()
        isShowingOverlay = false
    }

    // MARK: - Blink Reminder Overlay

    /// Shows a lightweight blink reminder on the main screen only.
    /// Auto-dismisses after 1 second. Non-interactive (`ignoresMouseEvents = true`).
    func showBlinkReminder(style: BlinkReminderStyle) {
        dismissBlinkReminder()

        guard let mainScreen = NSScreen.main else { return }

        let window = createBlinkWindow(for: mainScreen)

        switch style {
        case .banner:
            window.contentView = NSHostingView(rootView: BlinkBannerView())
        case .flash:
            window.contentView = NSHostingView(rootView: BlinkFlashView())
        case .animatedEye:
            window.contentView = NSHostingView(rootView: BlinkAnimatedEyeView())
        }

        window.alphaValue = 1
        window.orderFrontRegardless()
        blinkWindow = window

        // Auto-dismiss after 1.1 seconds (allow animations to complete)
        Task {
            try? await Task.sleep(for: .seconds(1.1))
            dismissBlinkReminder()
        }
    }

    /// Dismisses the blink reminder window if visible.
    func dismissBlinkReminder() {
        blinkWindow?.orderOut(nil)
        blinkWindow = nil
    }

    // MARK: - Private Helpers

    private func showOverlay<Content: View>(with content: Content) {
        dismiss() // Clear any existing overlays

        for screen in NSScreen.screens {
            let window = createOverlayWindow(for: screen)
            window.contentView = NSHostingView(rootView: content)
            window.alphaValue = 0
            window.orderFrontRegardless()

            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.3
                window.animator().alphaValue = 1
            }

            overlayWindows.append(window)
        }

        isShowingOverlay = true
    }

    private func createOverlayWindow(for screen: NSScreen) -> NSWindow {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            screen: screen
        )
        window.level = .screenSaver
        window.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary
        ]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.ignoresMouseEvents = false
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        return window
    }

    /// Creates a lightweight, non-interactive window for blink reminders.
    /// Uses `.popUpMenu` level — above most apps but below break overlays.
    private func createBlinkWindow(for screen: NSScreen) -> NSWindow {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            screen: screen
        )
        window.level = .popUpMenu
        window.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary
        ]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.ignoresMouseEvents = true  // Never blocks input
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        return window
    }

    // MARK: - Screen Change Observation

    private func observeScreenChanges() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.isShowingOverlay else { return }
                // Rebuild overlay windows for the new screen configuration
                self.overlayWindows.forEach { $0.orderOut(nil) }
                self.overlayWindows.removeAll()

                for screen in NSScreen.screens {
                    let window = self.createOverlayWindow(for: screen)
                    window.orderFrontRegardless()
                    self.overlayWindows.append(window)
                }
            }
        }
    }
}
