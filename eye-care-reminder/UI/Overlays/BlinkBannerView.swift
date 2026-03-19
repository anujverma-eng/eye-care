// BlinkBannerView.swift
// EyeGuardian — Blink Reminder Banner Overlay

import SwiftUI

// MARK: - BlinkBannerView

/// Small pill-shaped dark banner shown at top-center of screen.
/// Fades in/out in 1 second, ignores mouse events.
struct BlinkBannerView: View {

    @State private var isVisible = false

    var body: some View {
        VStack {
            if isVisible {
                bannerPill
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.3)) {
                isVisible = true
            }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.7))
                withAnimation(.easeInOut(duration: 0.3)) {
                    isVisible = false
                }
            }
        }
    }

    // MARK: - Banner Pill

    private var bannerPill: some View {
        HStack(spacing: EGSpacing.sm) {
            Image(systemName: "eye.fill")
                .font(.title3)
            Text("Blink!")
                .font(.title3.bold())
        }
        .foregroundStyle(.white)
        .padding(.horizontal, EGSpacing.lg)
        .padding(.vertical, EGSpacing.md)
        .background(
            Capsule()
                .fill(EGColor.surface)
                .shadow(color: .black.opacity(0.3), radius: 10, y: 4)
        )
        .padding(.top, 60)
    }
}
