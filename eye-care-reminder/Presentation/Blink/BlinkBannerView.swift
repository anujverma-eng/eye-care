// BlinkBannerView.swift
// EyeGuardian – Presentation/Blink

import SwiftUI

// MARK: - BlinkBannerView

/// Subtle top-center banner popup with "Blink!" text and eye icon.
/// Fades in/out within 1 second with glassmorphism capsule styling.
struct BlinkBannerView: View {

    @State private var opacity: Double = 0

    var body: some View {
        VStack {
            banner
                .opacity(opacity)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
        .onAppear {
            withAnimation(.easeIn(duration: 0.25)) {
                opacity = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.easeOut(duration: 0.35)) {
                    opacity = 0
                }
            }
        }
    }

    // MARK: - Banner Capsule

    private var banner: some View {
        HStack(spacing: 10) {
            Image(systemName: "eye.fill")
                .font(.title2)
                .foregroundStyle(.white)
                .symbolEffect(.bounce, options: .repeating)

            Text("Blink!")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule()
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
        }
        .padding(.top, 60)
    }
}
