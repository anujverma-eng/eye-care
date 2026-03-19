// TimerState.swift
// EyeGuardian — Timer State Machine Types

import Foundation

// MARK: - TimerPhase

/// The four phases the core timer cycles through.
enum TimerPhase: String, Sendable {
    case idle
    case working
    case warning
    case breaking
}

// MARK: - BlinkReminderStyle

/// Visual style for blink reminders.
enum BlinkReminderStyle: String, CaseIterable, Sendable, Codable {
    case banner
    case flash
    case animatedEye

    var displayName: String {
        switch self {
        case .banner:      return "Banner"
        case .flash:       return "Screen Flash"
        case .animatedEye: return "Animated Eye"
        }
    }

    var sfSymbol: String {
        switch self {
        case .banner:      return "text.bubble.fill"
        case .flash:       return "bolt.fill"
        case .animatedEye: return "eye.fill"
        }
    }
}

// MARK: - BlinkAudioStyle

/// Audio cue options for blink reminders.
enum BlinkAudioStyle: String, CaseIterable, Sendable, Codable {
    case none
    case chime   // "Tink"
    case beep    // "Pop"
    case voice   // "Blow"

    var displayName: String {
        switch self {
        case .none:  return "Off"
        case .chime: return "Chime"
        case .beep:  return "Beep"
        case .voice: return "Voice"
        }
    }

    var systemSoundName: String? {
        switch self {
        case .none:  return nil
        case .chime: return "Tink"
        case .beep:  return "Pop"
        case .voice: return "Blow"
        }
    }
}

// MARK: - OverlayStyle

/// User preference for break overlay appearance.
enum OverlayStyle: String, CaseIterable, Sendable, Codable {
    case blackout
    case blur

    var displayName: String {
        switch self {
        case .blackout: return "Blackout"
        case .blur:     return "Blur"
        }
    }
}

// MARK: - TimerPreset

/// Quick-setup presets for the onboarding wizard.
enum TimerPreset: String, CaseIterable, Sendable {
    case standard  // 20 min / 20 sec
    case pomodoro  // 25 min / 5 min
    case custom

    var displayName: String {
        switch self {
        case .standard: return "Default (20/20)"
        case .pomodoro: return "Pomodoro (25/5)"
        case .custom:   return "Custom"
        }
    }

    var workInterval: Int {
        switch self {
        case .standard: return 20
        case .pomodoro: return 25
        case .custom:   return 20
        }
    }

    var breakDuration: Int {
        switch self {
        case .standard: return 20
        case .pomodoro: return 300
        case .custom:   return 20
        }
    }
}
