// BreakRecord.swift
// EyeGuardian – Domain/Models

import Foundation
import SwiftData

// MARK: - BreakType

/// Categorises how a break event was handled by the user.
enum BreakType: String, Codable, Sendable {
    case completed
    case snoozed
    case skipped
}

// MARK: - BreakRecord

/// A single break event stored in SwiftData for compliance tracking.
@Model
final class BreakRecord {
    var date: Date
    var type: String          // Stored as raw string for SwiftData compatibility
    var snoozeDuration: Int?  // Seconds snoozed, nil if not applicable

    init(date: Date = .now, type: BreakType, snoozeDuration: Int? = nil) {
        self.date = date
        self.type = type.rawValue
        self.snoozeDuration = snoozeDuration
    }

    /// Convenience accessor for the typed enum.
    var breakType: BreakType {
        BreakType(rawValue: type) ?? .completed
    }
}
