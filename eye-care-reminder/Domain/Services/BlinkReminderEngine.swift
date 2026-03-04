// BlinkReminderEngine.swift
// EyeGuardian – Domain/Services

import Foundation

// MARK: - BlinkReminderEngine

/// Independent timer that fires blink reminders between 20-minute break cycles.
/// Runs on MainActor since it directly drives UI state.
@MainActor @Observable
final class BlinkReminderEngine {

    // MARK: - State

    private(set) var isRunning: Bool = false
    private(set) var isPaused: Bool = false

    private let settings: AppSettings
    private var timerTask: Task<Void, Never>?

    /// Called each time a blink reminder should display.
    var onBlinkReminder: (() -> Void)?

    // MARK: - Init

    init(settings: AppSettings) {
        self.settings = settings
    }

    // MARK: - Public API

    /// Start the blink reminder loop. Respects `blinkRemindersEnabled`.
    func start() {
        guard settings.blinkRemindersEnabled else { return }
        stop()
        isRunning = true
        isPaused = false
        scheduleNext()
    }

    /// Stop and clear the blink timer entirely.
    func stop() {
        timerTask?.cancel()
        timerTask = nil
        isRunning = false
        isPaused = false
    }

    /// Pause without losing state (e.g. Meeting Mode).
    func pause() {
        guard isRunning, !isPaused else { return }
        timerTask?.cancel()
        timerTask = nil
        isPaused = true
    }

    /// Resume after a pause.
    func resume() {
        guard isRunning, isPaused else { return }
        isPaused = false
        scheduleNext()
    }

    /// Reset timer back to the configured interval (e.g. after a main break).
    func reset() {
        guard isRunning else { return }
        timerTask?.cancel()
        timerTask = nil
        isPaused = false
        scheduleNext()
    }

    // MARK: - Private

    private func scheduleNext() {
        let interval = settings.blinkInterval

        timerTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(interval))
            } catch {
                return // cancelled
            }

            guard let self, !Task.isCancelled else { return }

            // Fire the reminder
            self.onBlinkReminder?()

            // Schedule the next one
            self.scheduleNext()
        }
    }
}
