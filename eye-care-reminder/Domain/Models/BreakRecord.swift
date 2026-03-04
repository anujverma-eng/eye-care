// BreakRecord.swift
// EyeGuardian — SwiftData Model for Break Events

import Foundation
import SwiftData

/// Persists one record per break event (completed, snoozed, or skipped).
@Model
final class BreakRecord {
    var date: Date
    var type: String            // "completed" | "snoozed" | "skipped"
    var snoozeDuration: Int?    // minutes, only set when type == "snoozed"
    var workIntervalUsed: Int   // the work interval setting at the time (minutes)

    init(
        date: Date = .now,
        type: String,
        snoozeDuration: Int? = nil,
        workIntervalUsed: Int
    ) {
        self.date = date
        self.type = type
        self.snoozeDuration = snoozeDuration
        self.workIntervalUsed = workIntervalUsed
    }
}
