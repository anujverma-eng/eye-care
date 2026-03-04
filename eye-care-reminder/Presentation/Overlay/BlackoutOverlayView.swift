// BlackoutOverlayView.swift
// EyeGuardian – Presentation/Overlay

import SwiftUI
import AppKit

// MARK: - BlackoutOverlayView

/// Full-screen break enforcement overlay — either solid blackout or blurred.
/// Displays a circular countdown timer and eye care instructions.
struct BlackoutOverlayView: View {

    let secondsRemaining: Int
    let breakDuration: Int
    let useBlackout: Bool

    // MARK: - Body

    var body: some View {
        ZStack {
            background
            content
        }
        .ignoresSafeArea()
    }

    // MARK: - Background

    @ViewBuilder
    private var background: some View {
        if useBlackout {
            Color.black.ignoresSafeArea()
        } else {
            // True blur effect using NSVisualEffectView
            VisualEffectBlur(material: .fullScreenUI, blendingMode: .behindWindow)
                .ignoresSafeArea()
        }
    }

    // MARK: - Content

    private var content: some View {
        VStack(spacing: 32) {
            Spacer()

            circularTimer
            instructions

            Spacer()
        }
        .padding(40)
    }

    // MARK: - Circular Timer

    private var circularTimer: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.white.opacity(0.15), lineWidth: 6)
                .frame(width: 180, height: 180)

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.white.opacity(0.8),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: 180, height: 180)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)

            // Countdown text
            VStack(spacing: 4) {
                Text("\(secondsRemaining)")
                    .font(.system(size: 56, weight: .ultraLight, design: .monospaced))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())

                Text("seconds")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }

    // MARK: - Instructions

    private var instructions: some View {
        VStack(spacing: 12) {
            Text("Rest Your Eyes")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            VStack(spacing: 6) {
                instructionRow(icon: "eye.slash.fill", text: "Close your eyes")
                instructionRow(icon: "arrow.up.forward.and.arrow.down.backward", text: "Look 20 feet away")
                instructionRow(icon: "eye.fill", text: "Blink 20 times")
            }
        }
    }

    private func instructionRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 24)

            Text(text)
                .font(.body)
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    // MARK: - Helpers

    private var progress: CGFloat {
        guard breakDuration > 0 else { return 0 }
        return CGFloat(secondsRemaining) / CGFloat(breakDuration)
    }
}

// MARK: - VisualEffectBlur (NSVisualEffectView wrapper)

/// NSViewRepresentable wrapper for macOS blur using NSVisualEffectView.
struct VisualEffectBlur: NSViewRepresentable {

    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
