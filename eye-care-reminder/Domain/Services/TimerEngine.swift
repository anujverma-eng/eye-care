// TimerEngine.swift
// EyeGuardian — Core 20-20-20 Timer (Actor)

import Foundation
import AppKit

// MARK: - TimerEngineDelegate

/// Callback protocol — implemented by MenuBarViewModel on @MainActor.
@MainActor
protocol TimerEngineDelegate: AnyObject, Sendable {
    func timerDidTick(secondsRemaining: Int, phase: TimerPhase)
    func timerDidTransition(to phase: TimerPhase)
    func timerDidRequestWarning()
    func timerDidRequestBreak()
    func timerDidFinishBreak()
}

// MARK: - TimerEngine

/// Thread-safe actor managing the 20-20-20 countdown cycle.
///
/// State machine: `idle → working → warning → breaking → working` (loops).
actor TimerEngine {

    // MARK: - Configuration

    private var workInterval: Int       // seconds
    private var warningDuration: Int    // seconds
    private var breakDuration: Int      // seconds

    // MARK: - State

    private(set) var phase: TimerPhase = .idle
    private var secondsRemaining: Int = 0
    private var timerTask: Task<Void, Never>?
    private var isPaused: Bool = false
    private var activityToken: NSObjectProtocol?
    private var lastPhaseBeforeWorking: TimerPhase = .idle

    // MARK: - Delegate (stored as MainActor-isolated reference)

    private weak var delegate: (any TimerEngineDelegate)?

    // MARK: - Workspace Observers (for sleep/wake)

    private var sleepObserver: NSObjectProtocol?
    private var wakeObserver: NSObjectProtocol?

    // MARK: - Init

    init(workInterval: Int = 1200,
         warningDuration: Int = 5,
         breakDuration: Int = 20) {
        self.workInterval = workInterval
        self.warningDuration = warningDuration
        self.breakDuration = breakDuration
    }

    // MARK: - Configuration Update

    func updateConfiguration(workInterval: Int, warningDuration: Int, breakDuration: Int) {
        self.workInterval = workInterval
        self.warningDuration = warningDuration
        self.breakDuration = breakDuration
    }

    // MARK: - Delegate

    func setDelegate(_ delegate: any TimerEngineDelegate) {
        self.delegate = delegate
    }

    // MARK: - Start / Stop

    func start() {
        stop()
        registerSleepWakeObservers()
        beginEnergyActivity()
        transition(to: .working)
    }

    func stop() {
        timerTask?.cancel()
        timerTask = nil
        isPaused = false
        removeSleepWakeObservers()
        endEnergyActivity()
        transition(to: .idle)
    }

    // MARK: - Pause / Resume

    func pause() {
        isPaused = true
        timerTask?.cancel()
        timerTask = nil
    }

    func resume() {
        guard isPaused else { return }
        isPaused = false
        startCountdown()
    }

    // MARK: - Snooze

    func snooze(minutes: Int) {
        timerTask?.cancel()
        timerTask = nil
        secondsRemaining = minutes * 60
        phase = .working
        let capturedDelegate = delegate
        Task { @MainActor in
            capturedDelegate?.timerDidTransition(to: .working)
        }
        startCountdown()
    }

    // MARK: - Skip

    func skipToBreak() {
        timerTask?.cancel()
        timerTask = nil
        transition(to: .warning)
    }

    func skipBreak() {
        timerTask?.cancel()
        timerTask = nil
        transition(to: .working)
    }

    // MARK: - State Machine

    private func transition(to newPhase: TimerPhase) {
        phase = newPhase

        switch newPhase {
        case .idle:
            secondsRemaining = 0
        case .working:
            secondsRemaining = workInterval
        case .warning:
            secondsRemaining = warningDuration
        case .breaking:
            secondsRemaining = breakDuration
        }

        let captured = newPhase
        let wasBreaking = lastPhaseBeforeWorking == .breaking
        let capturedDelegate = delegate

        Task { @MainActor in
            capturedDelegate?.timerDidTransition(to: captured)

            switch captured {
            case .warning:  capturedDelegate?.timerDidRequestWarning()
            case .breaking: capturedDelegate?.timerDidRequestBreak()
            case .working where wasBreaking:
                capturedDelegate?.timerDidFinishBreak()
            default: break
            }
        }

        if newPhase != .idle {
            startCountdown()
        }
    }

    private func startCountdown() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }

                let remaining = await self.tick()
                if remaining <= 0 {
                    await self.advancePhase()
                    return
                }
            }
        }
    }

    private func tick() -> Int {
        secondsRemaining -= 1
        let remaining = secondsRemaining
        let currentPhase = phase
        let capturedDelegate = delegate

        Task { @MainActor in
            capturedDelegate?.timerDidTick(secondsRemaining: remaining, phase: currentPhase)
        }

        return remaining
    }

    private func advancePhase() {
        lastPhaseBeforeWorking = phase

        switch phase {
        case .idle:     break
        case .working:  transition(to: .warning)
        case .warning:  transition(to: .breaking)
        case .breaking: transition(to: .working)
        }
    }

    // MARK: - Energy Activity

    private func beginEnergyActivity() {
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .idleSystemSleepDisabled],
            reason: "EyeGuardian timer must remain accurate"
        )
    }

    private func endEnergyActivity() {
        if let token = activityToken {
            ProcessInfo.processInfo.endActivity(token)
            activityToken = nil
        }
    }

    // MARK: - Sleep / Wake Observers

    private func registerSleepWakeObservers() {
        let workspace = NSWorkspace.shared
        let nc = workspace.notificationCenter

        sleepObserver = nc.addObserver(
            forName: NSWorkspace.willSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { await self.pause() }
        }

        wakeObserver = nc.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { await self.resume() }
        }
    }

    private func removeSleepWakeObservers() {
        let nc = NSWorkspace.shared.notificationCenter
        if let observer = sleepObserver {
            nc.removeObserver(observer)
            sleepObserver = nil
        }
        if let observer = wakeObserver {
            nc.removeObserver(observer)
            wakeObserver = nil
        }
    }
}
