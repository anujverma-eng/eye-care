// EyeExerciseEngine.swift
// EyeGuardian — Eye Exercise Sessions [PRO]

import Foundation

// MARK: - Exercise

/// One exercise in a session.
struct Exercise: Identifiable, Sendable {
    let id = UUID()
    let name: String
    let durationSeconds: Int
    let description: String
    let sfSymbol: String
}

// MARK: - EyeExerciseEngine

/// Triggers eye exercise sessions after continuous work time.
@MainActor @Observable
final class EyeExerciseEngine {

    // MARK: - Exercises

    static let exercises: [Exercise] = [
        Exercise(name: "Eyeball Rotations", durationSeconds: 20,
                 description: "Slowly rotate your eyes in a full circle", sfSymbol: "arrow.circlepath"),
        Exercise(name: "Focus Shift", durationSeconds: 20,
                 description: "Look at something near, then far away", sfSymbol: "arrow.up.arrow.down"),
        Exercise(name: "Palming", durationSeconds: 30,
                 description: "Cover your eyes gently with your palms", sfSymbol: "hand.raised.fill"),
        Exercise(name: "Rapid Blinking", durationSeconds: 15,
                 description: "Blink rapidly for the duration", sfSymbol: "eye.fill"),
        Exercise(name: "Figure-8 Movement", durationSeconds: 20,
                 description: "Trace a figure-8 with your eyes", sfSymbol: "infinity")
    ]

    // MARK: - State

    private(set) var isSessionActive: Bool = false
    private(set) var currentExerciseIndex: Int = 0
    private(set) var exerciseSecondsRemaining: Int = 0
    private(set) var continuousWorkMinutes: Int = 0

    var intervalMinutes: Int = 120
    var onExerciseWarning: (() -> Void)?
    var onExerciseStart: (() -> Void)?
    var onExerciseComplete: ((Int) -> Void)?  // completed count

    // MARK: - Private

    private var workTrackingTask: Task<Void, Never>?
    private var exerciseTask: Task<Void, Never>?

    // MARK: - Current Exercise

    var currentExercise: Exercise? {
        guard currentExerciseIndex < Self.exercises.count else { return nil }
        return Self.exercises[currentExerciseIndex]
    }

    var totalExercises: Int { Self.exercises.count }

    var exerciseProgress: Double {
        guard let exercise = currentExercise, exercise.durationSeconds > 0 else { return 0 }
        return 1.0 - (Double(exerciseSecondsRemaining) / Double(exercise.durationSeconds))
    }

    // MARK: - Start / Stop Work Tracking

    func startTracking() {
        guard EntitlementManager.shared.canUseEyeExercises else { return }
        stopTracking()
        continuousWorkMinutes = 0
        workTrackingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                guard !Task.isCancelled, let self else { return }
                self.continuousWorkMinutes += 1
                if self.continuousWorkMinutes >= self.intervalMinutes {
                    self.onExerciseWarning?()
                }
            }
        }
    }

    func stopTracking() {
        workTrackingTask?.cancel()
        workTrackingTask = nil
    }

    func resetWorkTime() {
        continuousWorkMinutes = 0
    }

    // MARK: - Session Control

    func startSession() {
        guard !isSessionActive else { return }
        isSessionActive = true
        currentExerciseIndex = 0
        onExerciseStart?()
        runCurrentExercise()
    }

    func skipCurrentExercise() {
        exerciseTask?.cancel()
        advanceToNext()
    }

    func skipAll() {
        exerciseTask?.cancel()
        endSession(completed: currentExerciseIndex)
    }

    // MARK: - Exercise Runner

    private func runCurrentExercise() {
        guard let exercise = currentExercise else {
            endSession(completed: Self.exercises.count)
            return
        }

        exerciseSecondsRemaining = exercise.durationSeconds

        exerciseTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }

                self.exerciseSecondsRemaining -= 1
                if self.exerciseSecondsRemaining <= 0 {
                    self.advanceToNext()
                    return
                }
            }
        }
    }

    private func advanceToNext() {
        currentExerciseIndex += 1
        if currentExerciseIndex < Self.exercises.count {
            runCurrentExercise()
        } else {
            endSession(completed: Self.exercises.count)
        }
    }

    private func endSession(completed: Int) {
        isSessionActive = false
        exerciseTask?.cancel()
        exerciseTask = nil
        continuousWorkMinutes = 0
        onExerciseComplete?(completed)
    }
}
