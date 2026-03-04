// ExerciseRecord.swift
// EyeGuardian — SwiftData Model for Eye Exercise Sessions [PRO]

import Foundation
import SwiftData

/// Persists one record per completed eye exercise session.
@Model
final class ExerciseRecord {
    var date: Date
    var exercisesCompleted: Int  // 0–5 exercises done in the session
    var skipped: Bool            // true if the user skipped the entire session

    init(date: Date = .now, exercisesCompleted: Int = 0, skipped: Bool = false) {
        self.date = date
        self.exercisesCompleted = exercisesCompleted
        self.skipped = skipped
    }
}
