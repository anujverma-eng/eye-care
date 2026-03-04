// WarningOverlayView.swift
// EyeGuardian — 5-Second Pre-Break Warning

import SwiftUI

// MARK: - WarningOverlayView

/// Dark semi-transparent overlay with countdown and snooze buttons.
struct WarningOverlayView: View {

    // MARK: - Properties

    let secondsRemaining: Int
    let snoozeOptions: [Int]       // e.g. [1, 5, 10]
    let onSnooze: (Int) -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()

            VStack(spacing: EGSpacing.lg) {
                countdownSection
                snoozeSection
                keyboardHint
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Countdown

    private var countdownSection: some View {
        VStack(spacing: EGSpacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)

            Text("Break in \(secondsRemaining)…")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(EGColor.textPrimary)
        }
    }

    // MARK: - Snooze Buttons

    private var snoozeSection: some View {
        VStack(spacing: EGSpacing.sm) {
            Text("Snooze")
                .font(.headline)
                .foregroundStyle(EGColor.textSecondary)

            HStack(spacing: EGSpacing.md) {
                ForEach(snoozeOptions, id: \.self) { minutes in
                    Button {
                        onSnooze(minutes)
                    } label: {
                        Text("\(minutes) min")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, EGSpacing.lg)
                            .padding(.vertical, EGSpacing.md)
                            .background(EGColor.accent, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Keyboard Hint

    private var keyboardHint: some View {
        Text("Press Space or Esc to snooze \(snoozeOptions.first ?? 1) min")
            .font(.caption)
            .foregroundStyle(EGColor.textSecondary.opacity(0.6))
    }
}
