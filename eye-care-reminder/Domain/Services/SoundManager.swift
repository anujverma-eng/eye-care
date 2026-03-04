// SoundManager.swift
// EyeGuardian — System Sound Playback

import AppKit

// MARK: - SoundManager

/// Plays macOS system sounds for break and blink event cues.
@MainActor
final class SoundManager {

    // MARK: - Playback

    /// Plays a named system sound (e.g., "Purr", "Hero", "Tink", "Pop", "Blow").
    func play(_ name: String) {
        guard let sound = NSSound(named: NSSound.Name(name)) else {
            print("[SoundManager] Sound '\(name)' not found")
            return
        }
        sound.stop()   // reset if already playing
        sound.play()
    }

    /// Plays the break-start sound ("Purr").
    func playBreakStart() {
        play("Purr")
    }

    /// Plays the break-end sound ("Hero").
    func playBreakEnd() {
        play("Hero")
    }

    /// Plays a blink reminder sound based on the user's preference.
    func playBlinkSound(_ style: BlinkAudioStyle) {
        guard let name = style.systemSoundName else { return }
        play(name)
    }
}
