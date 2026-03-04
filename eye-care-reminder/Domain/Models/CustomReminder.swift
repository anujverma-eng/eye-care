// CustomReminder.swift
// EyeGuardian — SwiftData Model for User-Created Reminders [PRO]

import Foundation
import SwiftData

/// A user-created custom reminder (e.g., "Drink water", "Stretch").
@Model
final class CustomReminder {
    var title: String           // e.g. "Drink water"
    var message: String         // e.g. "Stay hydrated!"
    var intervalMinutes: Int    // 1–480
    var soundName: String       // system sound name
    var overlayColor: String    // hex color string, e.g. "#34C759"
    var isEnabled: Bool
    var lastFiredAt: Date?

    init(
        title: String = "Reminder",
        message: String = "",
        intervalMinutes: Int = 30,
        soundName: String = "Tink",
        overlayColor: String = "#0A84FF",
        isEnabled: Bool = true,
        lastFiredAt: Date? = nil
    ) {
        self.title = title
        self.message = message
        self.intervalMinutes = intervalMinutes
        self.soundName = soundName
        self.overlayColor = overlayColor
        self.isEnabled = isEnabled
        self.lastFiredAt = lastFiredAt
    }
}
