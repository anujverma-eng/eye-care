// BlackoutOverlayView.swift
// EyeGuardian — Enforced Break Overlay

import SwiftUI

// MARK: - BlackoutOverlayView

/// Full-screen break overlay with countdown ring and eye care instructions.
/// Cannot be dismissed early.
struct BlackoutOverlayView: View {

    // MARK: - Properties

    let secondsRemaining: Int
    let totalDuration: Int

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(spacing: EGSpacing.xl) {
                Spacer()
                ringSection
                instructionSection
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Ring Countdown

    private var ringSection: some View {
        let progress = totalDuration > 0
            ? 1.0 - (Double(secondsRemaining) / Double(totalDuration))
            : 0.0

        return VStack(spacing: EGSpacing.md) {
            RingTimerView(
                progress: progress,
                color: .white,
                size: 180,
                label: "\(secondsRemaining)"
            )

            Text("seconds remaining")
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)
        }
    }

    // MARK: - Instructions

    private var instructionSection: some View {
        VStack(spacing: EGSpacing.md) {
            Text("Rest your eyes")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(EGColor.textPrimary)

            Text("Look 20 feet away · Blink 20 times · Close your eyes")
                .font(.title3)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}
