// BlinkAnimatedEyeView.swift
// EyeGuardian – Presentation/Blink

import SwiftUI

// MARK: - BlinkAnimatedEyeView

/// Centered animated blinking eye icon that scales up and fades in/out within 1 second.
struct BlinkAnimatedEyeView: View {

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var showsClosed: Bool = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.15)
                .ignoresSafeArea()
                .opacity(opacity)

            VStack(spacing: 12) {
                Image(systemName: showsClosed ? "eye.slash.fill" : "eye.fill")
                    .font(.system(size: 72, weight: .light))
                    .foregroundStyle(.white)
                    .contentTransition(.symbolEffect(.replace))
                    .shadow(color: .cyan.opacity(0.6), radius: 20)

                Text("Blink!")
                    .font(.system(.title2, design: .rounded, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            // Animate in
            withAnimation(.spring(duration: 0.3, bounce: 0.4)) {
                scale = 1.0
                opacity = 1.0
            }

            // Blink animation — close eye
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    showsClosed = true
                }
            }

            // Blink animation — open eye
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    showsClosed = false
                }
            }

            // Fade out
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation(.easeOut(duration: 0.3)) {
                    scale = 1.1
                    opacity = 0
                }
            }
        }
    }
}
