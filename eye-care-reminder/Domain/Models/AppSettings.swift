// AppSettings.swift
// EyeGuardian – Domain/Models

import SwiftUI

// MARK: - AppSettings

/// Centralized user preferences persisted via UserDefaults.
/// Uses `@Observable` with **stored** properties so SwiftUI correctly observes changes.
/// Each property syncs to UserDefaults on `didSet` and loads from UserDefaults in `init`.
@MainActor @Observable
final class AppSettings {

    // MARK: - Timer

    /// Work interval in seconds (default: 1200 = 20 minutes).
    var workInterval: Int {
        didSet { UserDefaults.standard.set(workInterval, forKey: "workInterval") }
    }

    /// Break duration in seconds (default: 20).
    var breakDuration: Int {
        didSet { UserDefaults.standard.set(breakDuration, forKey: "breakDuration") }
    }

    /// Warning duration in seconds before the break starts (default: 5).
    var warningDuration: Int {
        didSet { UserDefaults.standard.set(warningDuration, forKey: "warningDuration") }
    }

    // MARK: - Snooze

    /// Available snooze options in seconds.
    var snoozeOptions: [Int] {
        didSet { UserDefaults.standard.set(snoozeOptions, forKey: "snoozeOptions") }
    }

    // MARK: - Appearance & Sound

    /// When true, shows a full blackout screen; when false, uses a blurred overlay.
    var useBlackout: Bool {
        didSet { UserDefaults.standard.set(useBlackout, forKey: "useBlackout") }
    }

    /// Enable or disable audio cue when break starts/ends.
    var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled") }
    }

    // MARK: - Blink Reminders

    /// Master toggle for blink reminders.
    var blinkRemindersEnabled: Bool {
        didSet { UserDefaults.standard.set(blinkRemindersEnabled, forKey: "blinkRemindersEnabled") }
    }

    /// Blink reminder interval in seconds (default: 120 = 2 minutes).
    var blinkInterval: Int {
        didSet { UserDefaults.standard.set(blinkInterval, forKey: "blinkInterval") }
    }

    /// Visual style for blink reminders.
    var blinkReminderStyle: BlinkReminderStyle {
        didSet { UserDefaults.standard.set(blinkReminderStyle.rawValue, forKey: "blinkReminderStyle") }
    }

    /// Whether to play audio for blink reminders.
    var blinkAudioEnabled: Bool {
        didSet { UserDefaults.standard.set(blinkAudioEnabled, forKey: "blinkAudioEnabled") }
    }

    /// Which audio cue to play for blink reminders.
    var blinkAudioCue: BlinkAudioCue {
        didSet { UserDefaults.standard.set(blinkAudioCue.rawValue, forKey: "blinkAudioCue") }
    }

    // MARK: - Onboarding

    /// Set to true after the user completes the 5-step onboarding.
    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding") }
    }

    // MARK: - Init

    init() {
        let ud = UserDefaults.standard

        let storedWork = ud.integer(forKey: "workInterval")
        self.workInterval = storedWork > 0 ? storedWork.clamped(to: 60...7200) : 1200

        let storedBreak = ud.integer(forKey: "breakDuration")
        self.breakDuration = storedBreak > 0 ? storedBreak.clamped(to: 5...120) : 20

        let storedWarning = ud.integer(forKey: "warningDuration")
        self.warningDuration = storedWarning > 0 ? storedWarning.clamped(to: 3...15) : 5

        self.snoozeOptions = (ud.array(forKey: "snoozeOptions") as? [Int]) ?? [60, 300, 600]
        self.useBlackout = ud.object(forKey: "useBlackout") as? Bool ?? true
        self.soundEnabled = ud.object(forKey: "soundEnabled") as? Bool ?? true

        self.blinkRemindersEnabled = ud.object(forKey: "blinkRemindersEnabled") as? Bool ?? true

        let storedBlink = ud.integer(forKey: "blinkInterval")
        self.blinkInterval = storedBlink > 0 ? storedBlink.clamped(to: 10...600) : 120

        let styleRaw = ud.string(forKey: "blinkReminderStyle") ?? ""
        self.blinkReminderStyle = BlinkReminderStyle(rawValue: styleRaw) ?? .banner

        self.blinkAudioEnabled = ud.object(forKey: "blinkAudioEnabled") as? Bool ?? false

        let cueRaw = ud.string(forKey: "blinkAudioCue") ?? ""
        self.blinkAudioCue = BlinkAudioCue(rawValue: cueRaw) ?? .chime

        self.hasCompletedOnboarding = ud.bool(forKey: "hasCompletedOnboarding")
    }
}

// MARK: - Int Helpers

extension Int {
    /// Clamps self within the given range.
    func clamped(to range: ClosedRange<Int>) -> Int {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
