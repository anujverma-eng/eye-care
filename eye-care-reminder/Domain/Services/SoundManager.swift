// SoundManager.swift
// EyeGuardian – Domain/Services

import AppKit

// MARK: - SoundManager

/// Plays system audio cues for break and blink events.
/// Respects the user's `soundEnabled` and `blinkAudioEnabled` preferences.
@MainActor
final class SoundManager {

    private let settings: AppSettings

    init(settings: AppSettings) {
        self.settings = settings
    }

    // MARK: - Break Sounds

    /// Plays a gentle sound when a break is about to start.
    func playWarningSound() {
        guard settings.soundEnabled else { return }
        playSystemSound(named: "Purr")
    }

    /// Plays a completion sound when a break ends.
    func playBreakEndSound() {
        guard settings.soundEnabled else { return }
        playSystemSound(named: "Hero")
    }

    // MARK: - Blink Sounds

    /// Plays the user-selected audio cue for a blink reminder.
    func playBlinkSound() {
        guard settings.blinkAudioEnabled else { return }
        playSystemSound(named: settings.blinkAudioCue.systemSoundName)
    }

    /// Plays a preview of a specific audio cue (for settings UI).
    func previewBlinkSound(cue: BlinkAudioCue) {
        playSystemSound(named: cue.systemSoundName)
    }

    // MARK: - Private

    private func playSystemSound(named name: String) {
        if let sound = NSSound(named: NSSound.Name(name)) {
            sound.play()
        }
    }
}
