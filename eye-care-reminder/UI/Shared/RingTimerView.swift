// RingTimerView.swift
// EyeGuardian — Animated Circular Progress Ring

import SwiftUI

// MARK: - RingTimerView

/// DeskRest-style animated countdown ring, used in popover, overlays, and stats.
struct RingTimerView: View {

    // MARK: - Parameters

    let progress: Double    // 0.0 – 1.0
    let color: Color
    let size: CGFloat
    let label: String

    // MARK: - Body

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(color.opacity(0.2), lineWidth: ringWidth)

            // Progress ring
            Circle()
                .trim(from: 0, to: CGFloat(clampedProgress))
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: ringWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)

            // Center label
            Text(label)
                .font(labelFont)
                .foregroundStyle(EGColor.textPrimary)
                .monospacedDigit()
        }
        .frame(width: size, height: size)
    }

    // MARK: - Private

    private var clampedProgress: Double {
        max(0, min(1, progress))
    }

    private var ringWidth: CGFloat {
        max(4, size * 0.06)
    }

    private var labelFont: Font {
        if size >= 100 {
            return .system(.title, design: .monospaced).monospacedDigit()
        }
        return .system(.caption, design: .monospaced).monospacedDigit()
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        RingTimerView(progress: 0.65, color: .blue, size: 120, label: "14:30")
        RingTimerView(progress: 0.3, color: .orange, size: 80, label: "3")
        RingTimerView(progress: 0.9, color: .red, size: 60, label: "18")
    }
    .padding()
    .background(EGColor.background)
}
