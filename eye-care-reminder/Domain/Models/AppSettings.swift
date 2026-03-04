// AppSettings.swift
// EyeGuardian — User Preferences (UserDefaults)

import Foundation
import SwiftUI

// MARK: - Settings Keys

/// All UserDefaults keys in one place — no inline string literals.
private enum SettingsKey: String {
    // Onboarding
    case hasCompletedOnboarding

    // Timer
    case workIntervalMinutes
    case breakDurationSeconds
    case warningDurationSeconds
    case snoozeOption1Minutes
    case snoozeOption2Minutes
    case snoozeOption3Minutes
    case overlayStyle
    case soundEnabled

    // Blink
    case blinkRemindersEnabled
    case blinkIntervalMinutes
    case blinkVisualStyle
    case blinkAudioStyle

    // Meeting
    case meetingModeActive
    case smartMeetingEnabled

    // Pro — Idle Detection
    case idleDetectionEnabled
    case idleThresholdMinutes

    // Pro — Eye Exercises
    case eyeExercisesEnabled
    case exerciseIntervalMinutes

    // Pro — Schedule Mode
    case scheduleModeEnabled
    case scheduleStartHour
    case scheduleStartMinute
    case scheduleEndHour
    case scheduleEndMinute
    case scheduleDaysOfWeek   // stored as comma-separated ints (1=Mon...7=Sun)

    // Pro — Apple Health
    case healthSyncEnabled
}

// MARK: - AppSettings

@MainActor @Observable
final class AppSettings {

    // MARK: - Onboarding

    var hasCompletedOnboarding: Bool {
        get { bool(for: .hasCompletedOnboarding) }
        set { set(newValue, for: .hasCompletedOnboarding) }
    }

    // MARK: - Timer Settings

    var workIntervalMinutes: Int {
        get { integer(for: .workIntervalMinutes, default: 20) }
        set { set(newValue, for: .workIntervalMinutes) }
    }

    var breakDurationSeconds: Int {
        get { integer(for: .breakDurationSeconds, default: 20) }
        set { set(newValue, for: .breakDurationSeconds) }
    }

    var warningDurationSeconds: Int {
        get { integer(for: .warningDurationSeconds, default: 5) }
        set { set(newValue, for: .warningDurationSeconds) }
    }

    var snoozeOption1Minutes: Int {
        get { integer(for: .snoozeOption1Minutes, default: 1) }
        set { set(newValue, for: .snoozeOption1Minutes) }
    }

    var snoozeOption2Minutes: Int {
        get { integer(for: .snoozeOption2Minutes, default: 5) }
        set { set(newValue, for: .snoozeOption2Minutes) }
    }

    var snoozeOption3Minutes: Int {
        get { integer(for: .snoozeOption3Minutes, default: 10) }
        set { set(newValue, for: .snoozeOption3Minutes) }
    }

    var overlayStyle: OverlayStyle {
        get {
            let raw = string(for: .overlayStyle, default: OverlayStyle.blackout.rawValue)
            return OverlayStyle(rawValue: raw) ?? .blackout
        }
        set { set(newValue.rawValue, for: .overlayStyle) }
    }

    var soundEnabled: Bool {
        get { bool(for: .soundEnabled, default: true) }
        set { set(newValue, for: .soundEnabled) }
    }

    // MARK: - Blink Settings

    var blinkRemindersEnabled: Bool {
        get { bool(for: .blinkRemindersEnabled, default: true) }
        set { set(newValue, for: .blinkRemindersEnabled) }
    }

    var blinkIntervalMinutes: Int {
        get { integer(for: .blinkIntervalMinutes, default: 2) }
        set { set(newValue, for: .blinkIntervalMinutes) }
    }

    var blinkVisualStyle: BlinkReminderStyle {
        get {
            let raw = string(for: .blinkVisualStyle, default: BlinkReminderStyle.banner.rawValue)
            return BlinkReminderStyle(rawValue: raw) ?? .banner
        }
        set { set(newValue.rawValue, for: .blinkVisualStyle) }
    }

    var blinkAudioStyle: BlinkAudioStyle {
        get {
            let raw = string(for: .blinkAudioStyle, default: BlinkAudioStyle.none.rawValue)
            return BlinkAudioStyle(rawValue: raw) ?? .none
        }
        set { set(newValue.rawValue, for: .blinkAudioStyle) }
    }

    // MARK: - Meeting Mode

    var meetingModeActive: Bool {
        get { bool(for: .meetingModeActive) }
        set { set(newValue, for: .meetingModeActive) }
    }

    var smartMeetingEnabled: Bool {
        get { bool(for: .smartMeetingEnabled) }
        set { set(newValue, for: .smartMeetingEnabled) }
    }

    // MARK: - Pro: Idle Detection

    var idleDetectionEnabled: Bool {
        get { bool(for: .idleDetectionEnabled) }
        set { set(newValue, for: .idleDetectionEnabled) }
    }

    var idleThresholdMinutes: Int {
        get { integer(for: .idleThresholdMinutes, default: 2) }
        set { set(newValue, for: .idleThresholdMinutes) }
    }

    // MARK: - Pro: Eye Exercises

    var eyeExercisesEnabled: Bool {
        get { bool(for: .eyeExercisesEnabled) }
        set { set(newValue, for: .eyeExercisesEnabled) }
    }

    var exerciseIntervalMinutes: Int {
        get { integer(for: .exerciseIntervalMinutes, default: 120) }
        set { set(newValue, for: .exerciseIntervalMinutes) }
    }

    // MARK: - Pro: Schedule Mode

    var scheduleModeEnabled: Bool {
        get { bool(for: .scheduleModeEnabled) }
        set { set(newValue, for: .scheduleModeEnabled) }
    }

    var scheduleStartHour: Int {
        get { integer(for: .scheduleStartHour, default: 9) }
        set { set(newValue, for: .scheduleStartHour) }
    }

    var scheduleStartMinute: Int {
        get { integer(for: .scheduleStartMinute, default: 0) }
        set { set(newValue, for: .scheduleStartMinute) }
    }

    var scheduleEndHour: Int {
        get { integer(for: .scheduleEndHour, default: 18) }
        set { set(newValue, for: .scheduleEndHour) }
    }

    var scheduleEndMinute: Int {
        get { integer(for: .scheduleEndMinute, default: 0) }
        set { set(newValue, for: .scheduleEndMinute) }
    }

    var scheduleDaysOfWeek: Set<Int> {
        get {
            let raw = string(for: .scheduleDaysOfWeek, default: "1,2,3,4,5")
            let parts = raw.split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
            return Set(parts)
        }
        set {
            let sorted = newValue.sorted()
            set(sorted.map(String.init).joined(separator: ","), for: .scheduleDaysOfWeek)
        }
    }

    // MARK: - Pro: Apple Health

    var healthSyncEnabled: Bool {
        get { bool(for: .healthSyncEnabled) }
        set { set(newValue, for: .healthSyncEnabled) }
    }

    // MARK: - Snooze Options Array

    var snoozeOptions: [Int] {
        [snoozeOption1Minutes, snoozeOption2Minutes, snoozeOption3Minutes]
    }

    // MARK: - Work Interval in Seconds

    var workIntervalSeconds: Int { workIntervalMinutes * 60 }
    var blinkIntervalSeconds: Int { blinkIntervalMinutes * 60 }

    // MARK: - Private Helpers

    private let defaults = UserDefaults.standard

    private func bool(for key: SettingsKey, default defaultValue: Bool = false) -> Bool {
        if defaults.object(forKey: key.rawValue) == nil { return defaultValue }
        return defaults.bool(forKey: key.rawValue)
    }

    private func integer(for key: SettingsKey, default defaultValue: Int = 0) -> Int {
        if defaults.object(forKey: key.rawValue) == nil { return defaultValue }
        return defaults.integer(forKey: key.rawValue)
    }

    private func string(for key: SettingsKey, default defaultValue: String = "") -> String {
        defaults.string(forKey: key.rawValue) ?? defaultValue
    }

    private func set(_ value: Any, for key: SettingsKey) {
        defaults.set(value, forKey: key.rawValue)
    }
}
