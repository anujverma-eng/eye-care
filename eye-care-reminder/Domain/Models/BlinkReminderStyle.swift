// BlinkReminderStyle.swift
// EyeGuardian – Domain/Models

/// Visual style for blink micro-reminders.
nonisolated enum BlinkReminderStyle: String, Codable, Sendable, CaseIterable {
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

    var iconName: String {
        switch self {
        case .banner:      return "text.bubble.fill"
        case .flash:       return "bolt.fill"
        case .animatedEye: return "eye.circle.fill"
        }
    }
}

/// Audio cue option for blink reminders.
nonisolated enum BlinkAudioCue: String, Codable, Sendable, CaseIterable {
    case chime
    case beep
    case voicePrompt

    var displayName: String {
        switch self {
        case .chime:       return "Chime"
        case .beep:        return "Beep"
        case .voicePrompt: return "Voice"
        }
    }

    /// Maps to macOS system sound names.
    var systemSoundName: String {
        switch self {
        case .chime:       return "Tink"
        case .beep:        return "Pop"
        case .voicePrompt: return "Blow"
        }
    }
}
