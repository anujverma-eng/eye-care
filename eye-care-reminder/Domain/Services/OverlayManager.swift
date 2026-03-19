// OverlayManager.swift
// EyeGuardian — NSWindow Overlay Management

import AppKit
import SwiftUI

// MARK: - OverlayManager

/// Creates and manages full-screen overlay windows across all screens and Spaces.
/// All overlay window creation MUST go through this manager.
@MainActor @Observable
final class OverlayManager {

    // MARK: - Active Windows

    private var warningWindows: [NSWindow] = []
    private var breakWindows: [NSWindow] = []
    private var blinkWindows: [NSWindow] = []

    // MARK: - Show Warning Overlay

    func showWarning<Content: View>(@ViewBuilder content: () -> Content) {
        dismissWarning()
        let view = content()
        warningWindows = makeOverlayWindows(
            content: view,
            level: .screenSaver,
            ignoresMouseEvents: false,
            backgroundColor: NSColor.black.withAlphaComponent(0.85)
        )
    }

    func dismissWarning() {
        fadeOutAndClose(windows: warningWindows)
        warningWindows = []
    }

    // MARK: - Show Break Overlay

    func showBreak<Content: View>(style: OverlayStyle, @ViewBuilder content: () -> Content) {
        dismissBreak()
        let view = content()
        let bgColor: NSColor = style == .blackout
            ? .black
            : .black.withAlphaComponent(0.7)

        breakWindows = makeOverlayWindows(
            content: view,
            level: .screenSaver,
            ignoresMouseEvents: true,
            backgroundColor: bgColor,
            useVibrancy: style == .blur
        )
    }

    func dismissBreak() {
        fadeOutAndClose(windows: breakWindows)
        breakWindows = []
    }

    // MARK: - Show Blink Overlay

    func showBlink<Content: View>(@ViewBuilder content: () -> Content) {
        dismissBlink()
        let view = content()
        blinkWindows = makeOverlayWindows(
            content: view,
            level: .popUpMenu,
            ignoresMouseEvents: true,
            backgroundColor: .clear
        )

        // Auto-dismiss after 1.1 seconds
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(1.1))
            self?.dismissBlink()
        }
    }

    func dismissBlink() {
        fadeOutAndClose(windows: blinkWindows)
        blinkWindows = []
    }

    // MARK: - Show Blink Flash (special case — full screen white flash)

    func showFlash() {
        let windows = makeOverlayWindows(
            content: Color.white.opacity(0.08),
            level: .popUpMenu,
            ignoresMouseEvents: true,
            backgroundColor: .clear
        )

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.0))
            self.fadeOutAndClose(windows: windows)
        }
    }

    // MARK: - Dismiss All

    func dismissAll() {
        dismissWarning()
        dismissBreak()
        dismissBlink()
    }

    // MARK: - Window Factory

    private func makeOverlayWindows<Content: View>(
        content: Content,
        level: NSWindow.Level,
        ignoresMouseEvents: Bool,
        backgroundColor: NSColor,
        useVibrancy: Bool = false
    ) -> [NSWindow] {
        NSScreen.screens.map { screen in
            let window = NSWindow(
                contentRect: screen.frame,
                styleMask: .borderless,
                backing: .buffered,
                defer: false
            )
            window.level = level
            window.isOpaque = false
            window.backgroundColor = backgroundColor
            window.ignoresMouseEvents = ignoresMouseEvents
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            window.hasShadow = false
            window.isReleasedWhenClosed = false

            if useVibrancy {
                let visualEffect = NSVisualEffectView(frame: screen.frame)
                visualEffect.material = .fullScreenUI
                visualEffect.blendingMode = .behindWindow
                visualEffect.state = .active
                window.contentView = visualEffect
            }

            let hostingView = NSHostingView(rootView: content)
            hostingView.frame = screen.frame

            if useVibrancy, let effectView = window.contentView as? NSVisualEffectView {
                hostingView.frame = effectView.bounds
                effectView.addSubview(hostingView)
            } else {
                window.contentView = hostingView
            }

            window.alphaValue = 0
            window.orderFrontRegardless()

            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = EGLayout.overlayFadeDuration
                window.animator().alphaValue = 1
            }

            return window
        }
    }

    // MARK: - Fade Out & Close

    private func fadeOutAndClose(windows: [NSWindow]) {
        for window in windows {
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = EGLayout.overlayFadeDuration
                window.animator().alphaValue = 0
            }, completionHandler: { [window] in
                MainActor.assumeIsolated {
                    window.close()
                }
            })
        }
    }
}
