// BlinkFlashView.swift
// EyeGuardian – Presentation/Blink

import SwiftUI

// MARK: - BlinkFlashView

/// Full-screen momentary dim/flash effect that auto-dismisses in 1 second.
/// Flashes the screen briefly light then fades to transparent.
struct BlinkFlashView: View {

    @State private var opacity: Double = 0

    var body: some View {
        Rectangle()
            .fill(Color.white)
            .opacity(opacity)
            .ignoresSafeArea()
            .onAppear {
                // Flash in quickly
                withAnimation(.easeIn(duration: 0.1)) {
                    opacity = 0.35
                }
                // Fade out slowly
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.easeOut(duration: 0.85)) {
                        opacity = 0
                    }
                }
            }
    }
}
