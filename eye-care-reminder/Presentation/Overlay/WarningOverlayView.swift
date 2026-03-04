// WarningOverlayView.swift
// EyeGuardian – Presentation/Overlay

import SwiftUI

// MARK: - WarningOverlayView

/// 5-second pre-break warning overlay with snooze buttons.
/// Shown on all screens via OverlayManager at .screenSaver level.
struct WarningOverlayView: View {

    let secondsRemaining: Int
    let snoozeOptions: [Int]
    let onSnooze: (Int) -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            // Semi-transparent dark background
            Color.black.opacity(0.75)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                warningIcon
                warningText
                snoozeButtons

                Spacer()
            }
            .padding(40)
        }
    }

    // MARK: - Sub-Views

    private var warningIcon: some View {
        Image(systemName: "eye.trianglebadge.exclamationmark.fill")
            .font(.system(size: 64))
            .foregroundStyle(.orange)
            .symbolEffect(.pulse, options: .repeating)
    }

    private var warningText: some View {
        VStack(spacing: 8) {
            Text("Break in \(secondsRemaining) seconds")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Your eyes need a rest. Close your eyes or look 20 feet away.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    private var snoozeButtons: some View {
        HStack(spacing: 16) {
            ForEach(snoozeOptions, id: \.self) { seconds in
                Button {
                    onSnooze(seconds)
                } label: {
                    Text("Snooze \(snoozeLabel(seconds))")
                        .font(.system(.body, weight: .medium))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Helpers

    private func snoozeLabel(_ seconds: Int) -> String {
        let minutes = seconds / 60
        return minutes == 1 ? "1 min" : "\(minutes) min"
    }
}
