// BlinkRecord.swift
// EyeGuardian – Domain/Models

import Foundation
import SwiftData

// MARK: - BlinkRecord

/// A single blink reminder event stored in SwiftData for compliance tracking.
@Model
final class BlinkRecord {
    var date: Date

    init(date: Date = .now) {
        self.date = date
    }
}
