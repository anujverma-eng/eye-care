// BlinkFlashView.swift
// EyeGuardian — Blink Reminder Screen Flash

import SwiftUI

// MARK: - BlinkFlashView

/// Full-screen white flash at 8% opacity for 1 second.
/// This is handled directly by OverlayManager.showFlash() —
/// this view exists for consistency but the flash is typically done
/// as a simple Color overlay.
struct BlinkFlashView: View {

    @State private var opacity: Double = 0

    var body: some View {
        Color.white
            .opacity(opacity)
            .ignoresSafeArea()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                withAnimation(.easeIn(duration: 0.1)) {
                    opacity = 0.08
                }
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(0.8))
                    withAnimation(.easeOut(duration: 0.2)) {
                        opacity = 0
                    }
                }
            }
    }
}
