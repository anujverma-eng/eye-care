// BlinkAnimatedEyeView.swift
// EyeGuardian — Blink Reminder Animated Eye Overlay

import SwiftUI

// MARK: - BlinkAnimatedEyeView

/// SF Symbol `eye.fill` that scales up (1.0→1.5x) and back with a blink animation.
/// Shown center-screen for 1 second, ignores mouse events.
struct BlinkAnimatedEyeView: View {

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.clear
                .ignoresSafeArea()

            Image(systemName: "eye.fill")
                .font(.system(size: 64))
                .foregroundStyle(EGColor.accent)
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // Scale up & fade in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.5
                opacity = 1.0
            }
            // Scale back down & fade out
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.5))
                withAnimation(.easeInOut(duration: 0.4)) {
                    scale = 1.0
                    opacity = 0
                }
            }
        }
    }
}
