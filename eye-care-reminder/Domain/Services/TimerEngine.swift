// TimerEngine.swift
// EyeGuardian – Domain/Services

import Foundation

// MARK: - TimerEngineDelegate

/// Callback protocol for the `TimerEngine` to notify the UI layer.
@MainActor
protocol TimerEngineDelegate: AnyObject, Sendable {
    func timerDidUpdate(secondsRemaining: Int, state: TimerState)
    func timerDidTransition(to state: TimerState)
}

// MARK: - TimerConfig

/// Snapshot of settings captured on MainActor, then sent into the actor.
struct TimerConfig: Sendable {
    let workInterval: Int
    let warningDuration: Int
    let breakDuration: Int
}

// MARK: - TimerEngine

/// Actor-isolated countdown engine that manages work → warning → break → work cycles.
/// Uses `ProcessInfo.beginActivity` to prevent macOS from throttling the process.
actor TimerEngine {

    // MARK: - Properties

    private nonisolated(unsafe) weak var delegate: (any TimerEngineDelegate)?
    private var config: TimerConfig

    private var state: TimerState = .idle
    private var secondsRemaining: Int = 0
    private var timerTask: Task<Void, Never>?
    private var activityToken: NSObjectProtocol?

    // MARK: - Init

    init(config: TimerConfig, delegate: (any TimerEngineDelegate)? = nil) {
        self.config = config
        self.delegate = delegate
    }

    // MARK: - Public API

    func setDelegate(_ delegate: any TimerEngineDelegate) {
        self.delegate = delegate
    }

    func updateConfig(_ config: TimerConfig) {
        self.config = config
    }

    /// Updates config and restarts the timer from the beginning if it's currently running.
    func restartWithNewConfig(_ config: TimerConfig) {
        self.config = config
        guard state != .idle else { return }
        timerTask?.cancel()
        timerTask = nil
        transitionTo(.working, seconds: config.workInterval)
    }

    func start() {
        guard state == .idle || state == .paused else { return }
        beginSystemActivity()
        transitionTo(.working, seconds: config.workInterval)
    }

    func pause() {
        guard state == .working || state == .warning else { return }
        timerTask?.cancel()
        timerTask = nil
        transitionTo(.paused, seconds: secondsRemaining)
    }

    func resume() {
        guard state == .paused else { return }
        beginSystemActivity()
        transitionTo(.working, seconds: secondsRemaining)
    }

    func snooze(seconds: Int) {
        timerTask?.cancel()
        timerTask = nil
        transitionTo(.snoozed, seconds: seconds)
        // Immediately start counting down the snooze
        transitionTo(.working, seconds: seconds)
    }

    func skipBreak() {
        timerTask?.cancel()
        timerTask = nil
        transitionTo(.working, seconds: config.workInterval)
    }

    func stop() {
        timerTask?.cancel()
        timerTask = nil
        endSystemActivity()
        state = .idle
        secondsRemaining = 0
        let d = delegate
        Task { @MainActor in
            d?.timerDidTransition(to: .idle)
        }
    }

    func currentState() -> TimerState { state }
    func currentSeconds() -> Int { secondsRemaining }

    // MARK: - State Machine

    private func transitionTo(_ newState: TimerState, seconds: Int) {
        timerTask?.cancel()
        state = newState
        secondsRemaining = seconds

        let d = delegate
        Task { @MainActor in
            d?.timerDidTransition(to: newState)
            d?.timerDidUpdate(secondsRemaining: seconds, state: newState)
        }

        timerTask = Task { [weak self] in
            guard let self else { return }
            await self.runCountdown()
        }
    }

    private func runCountdown() async {
        while secondsRemaining > 0 {
            do {
                try await Task.sleep(for: .seconds(1))
            } catch {
                return // Task was cancelled
            }

            guard !Task.isCancelled else { return }

            secondsRemaining -= 1

            let currentState = state
            let remaining = secondsRemaining
            let d = delegate

            Task { @MainActor in
                d?.timerDidUpdate(secondsRemaining: remaining, state: currentState)
            }
        }

        // Timer hit zero — advance the state machine
        await handleTimerExpired()
    }

    private func handleTimerExpired() async {
        switch state {
        case .working:
            transitionTo(.warning, seconds: config.warningDuration)

        case .warning:
            transitionTo(.breaking, seconds: config.breakDuration)

        case .breaking:
            // Break complete — loop back to working
            transitionTo(.working, seconds: config.workInterval)

        case .snoozed:
            transitionTo(.working, seconds: config.workInterval)

        case .idle, .paused:
            break
        }
    }

    // MARK: - System Activity

    private func beginSystemActivity() {
        guard activityToken == nil else { return }
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .idleSystemSleepDisabled],
            reason: "EyeGuardian timer is active"
        )
    }

    private func endSystemActivity() {
        if let token = activityToken {
            ProcessInfo.processInfo.endActivity(token)
            activityToken = nil
        }
    }
}
