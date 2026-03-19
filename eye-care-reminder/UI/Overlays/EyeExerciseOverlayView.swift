// EyeExerciseOverlayView.swift
// EyeGuardian — Eye Exercise Session Overlay [PRO]

import SwiftUI

// MARK: - EyeExerciseOverlayView

/// Full-screen overlay for guided eye exercise sessions.
struct EyeExerciseOverlayView: View {

    // MARK: - Properties

    @Bindable var engine: EyeExerciseEngine

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            if let exercise = engine.currentExercise {
                exerciseContent(exercise)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Exercise Content

    private func exerciseContent(_ exercise: Exercise) -> some View {
        VStack(spacing: EGSpacing.xl) {
            Spacer()

            // Exercise name
            Text(exercise.name)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(EGColor.textPrimary)

            // Animated icon
            Image(systemName: exercise.sfSymbol)
                .font(.system(size: 80))
                .foregroundStyle(EGColor.accent)
                .symbolEffect(.pulse)

            // Progress ring
            RingTimerView(
                progress: engine.exerciseProgress,
                color: EGColor.accent,
                size: 120,
                label: "\(engine.exerciseSecondsRemaining)"
            )

            // Description
            Text(exercise.description)
                .font(.title3)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)

            // Counter
            Text("Exercise \(engine.currentExerciseIndex + 1) of \(engine.totalExercises)")
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary.opacity(0.7))

            Spacer()

            // Controls
            HStack(spacing: EGSpacing.lg) {
                Button("Skip this exercise") {
                    engine.skipCurrentExercise()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)

                Button("Skip all") {
                    engine.skipAll()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(EGColor.destructive)
            }
            .padding(.bottom, EGSpacing.xl)
        }
    }
}
