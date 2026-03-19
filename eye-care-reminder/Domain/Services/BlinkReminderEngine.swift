// BlinkReminderEngine.swift
// EyeGuardian — Independent Blink Reminder Timer

import Foundation

// MARK: - BlinkReminderDelegate

@MainActor
protocol BlinkReminderDelegate: AnyObject {
    func blinkReminderDidFire()
}

// MARK: - BlinkReminderEngine

/// Runs independently from the main break timer.
/// Fires a blink reminder at a configurable interval, resets on break, pauses during meeting mode.
@MainActor @Observable
final class BlinkReminderEngine {

    // MARK: - State

    private(set) var isRunning: Bool = false
    private(set) var secondsUntilNextBlink: Int = 0

    // MARK: - Config

    var intervalSeconds: Int = 120  // default 2 minutes

    // MARK: - Delegate

    weak var delegate: (any BlinkReminderDelegate)?

    // MARK: - Private

    private var timerTask: Task<Void, Never>?

    // MARK: - Start / Stop

    func start() {
        stop()
        isRunning = true
        secondsUntilNextBlink = intervalSeconds
        startCountdown()
    }

    func stop() {
        timerTask?.cancel()
        timerTask = nil
        isRunning = false
        secondsUntilNextBlink = 0
    }

    func pause() {
        timerTask?.cancel()
        timerTask = nil
        isRunning = false
    }

    func resume() {
        guard !isRunning else { return }
        isRunning = true
        startCountdown()
    }

    /// Reset the blink timer (called when a main break occurs).
    func reset() {
        timerTask?.cancel()
        timerTask = nil
        secondsUntilNextBlink = intervalSeconds
        if isRunning {
            startCountdown()
        }
    }

    // MARK: - Countdown

    private func startCountdown() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }

                self.secondsUntilNextBlink -= 1

                if self.secondsUntilNextBlink <= 0 {
                    self.delegate?.blinkReminderDidFire()
                    self.secondsUntilNextBlink = self.intervalSeconds
                }
            }
        }
    }
}
