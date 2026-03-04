// BlinkRecord.swift
// EyeGuardian — SwiftData Model for Blink Reminder Events

import Foundation
import SwiftData

/// Persists one record per blink reminder shown.
@Model
final class BlinkRecord {
    var date: Date
    var acknowledged: Bool  // true if visible when shown (not during meeting mode)

    init(date: Date = .now, acknowledged: Bool = true) {
        self.date = date
        self.acknowledged = acknowledged
    }
}
