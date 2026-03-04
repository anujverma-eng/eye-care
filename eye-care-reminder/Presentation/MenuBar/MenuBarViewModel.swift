// MenuBarViewModel.swift
// EyeGuardian – Presentation/MenuBar

import SwiftUI
import SwiftData

// MARK: - MenuBarViewModel

/// Central ViewModel coordinating the timer engine, blink engine, overlay manager, and UI state.
/// Conforms to `TimerEngineDelegate` to receive timer callbacks.
@MainActor @Observable
final class MenuBarViewModel: TimerEngineDelegate {

    // MARK: - Dependencies

    let settings: AppSettings
    let overlayManager: OverlayManager
    let permissionsManager: PermissionsManager
    let soundManager: SoundManager
    private let timerEngine: TimerEngine
    private let blinkEngine: BlinkReminderEngine
    private let statsRepository: StatsRepository

    // MARK: - UI State

    private(set) var secondsRemaining: Int = 0
    private(set) var timerState: TimerState = .idle
    private(set) var isMeetingMode: Bool = false
    private(set) var todayStats: DailyStats = DailyStats(
        date: .now, breaksTaken: 0, snoozeCount: 0, skippedCount: 0, blinksShown: 0
    )
    private(set) var weeklyStats: [DailyStats] = []

    // MARK: - Computed

    /// Formatted countdown string for the menu bar (mm:ss).
    var formattedTime: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Menu bar icon changes based on state — eye.slash.fill during Meeting Mode.
    var menuBarIcon: String {
        if isMeetingMode {
            return "eye.slash.fill"
        }
        switch timerState {
        case .breaking, .warning:
            return "eye.trianglebadge.exclamationmark.fill"
        default:
            return "eye.fill"
        }
    }

    /// Whether the popover should show the "Start" button vs timer controls.
    var isTimerActive: Bool {
        timerState != .idle
    }

    // MARK: - Init

    init(settings: AppSettings, modelContainer: ModelContainer) {
        self.settings = settings
        self.overlayManager = OverlayManager()
        self.permissionsManager = PermissionsManager()
        self.soundManager = SoundManager(settings: settings)
        self.statsRepository = StatsRepository(modelContainer: modelContainer)
        self.blinkEngine = BlinkReminderEngine(settings: settings)

        let config = TimerConfig(
            workInterval: settings.workInterval,
            warningDuration: settings.warningDuration,
            breakDuration: settings.breakDuration
        )
        self.timerEngine = TimerEngine(config: config)

        Task {
            await timerEngine.setDelegate(self)
        }

        // Wire blink engine callback
        blinkEngine.onBlinkReminder = { [weak self] in
            self?.handleBlinkReminder()
        }
    }

    // MARK: - Helpers

    /// Creates a fresh TimerConfig snapshot from current settings.
    private func makeConfig() -> TimerConfig {
        TimerConfig(
            workInterval: settings.workInterval,
            warningDuration: settings.warningDuration,
            breakDuration: settings.breakDuration
        )
    }

    // MARK: - Actions

    func startTimer() {
        Task {
            await timerEngine.updateConfig(makeConfig())
            await timerEngine.start()
        }
        blinkEngine.start()
    }

    /// Called when user changes settings — immediately pushes new config to the running timer.
    func applySettingsAndRestart() {
        let newConfig = makeConfig()
        Task {
            await timerEngine.restartWithNewConfig(newConfig)
        }
        // Also restart blink engine to pick up new interval
        if blinkEngine.isRunning {
            blinkEngine.stop()
            blinkEngine.start()
        }
    }

    func snooze(seconds: Int) {
        overlayManager.dismiss()
        Task {
            try? await statsRepository.recordBreak(type: .snoozed, snoozeDuration: seconds)
            await timerEngine.snooze(seconds: seconds)
            await refreshStats()
        }
    }

    func skipBreak() {
        overlayManager.dismiss()
        Task {
            try? await statsRepository.recordBreak(type: .skipped)
            await timerEngine.skipBreak()
            await refreshStats()
        }
    }

    func toggleMeetingMode() {
        isMeetingMode.toggle()
        if isMeetingMode {
            Task { await timerEngine.pause() }
            blinkEngine.pause()
        } else {
            Task { await timerEngine.resume() }
            blinkEngine.resume()
        }
    }

    func refreshStats() async {
        do {
            todayStats = try await statsRepository.todayStats()
            weeklyStats = try await statsRepository.weeklyStats()
        } catch {
            // Stats refresh failed silently — non-critical
        }
    }

    // MARK: - Blink Reminder Handler

    private func handleBlinkReminder() {
        // Don't show during active break/warning overlays
        guard timerState == .working else { return }

        overlayManager.showBlinkReminder(style: settings.blinkReminderStyle)
        soundManager.playBlinkSound()

        Task {
            try? await statsRepository.recordBlink()
            await refreshStats()
        }
    }

    // MARK: - TimerEngineDelegate

    nonisolated func timerDidUpdate(secondsRemaining: Int, state: TimerState) {
        Task { @MainActor in
            self.secondsRemaining = secondsRemaining
            self.timerState = state

            // Update overlay content in real-time
            if state == .warning {
                overlayManager.updateOverlay(with: WarningOverlayView(
                    secondsRemaining: secondsRemaining,
                    snoozeOptions: settings.snoozeOptions,
                    onSnooze: { [weak self] duration in self?.snooze(seconds: duration) }
                ))
            } else if state == .breaking {
                overlayManager.updateOverlay(with: BlackoutOverlayView(
                    secondsRemaining: secondsRemaining,
                    breakDuration: settings.breakDuration,
                    useBlackout: settings.useBlackout
                ))
            }
        }
    }

    nonisolated func timerDidTransition(to state: TimerState) {
        Task { @MainActor in
            self.timerState = state

            switch state {
            case .warning:
                soundManager.playWarningSound()
                // Pause blink reminders during break sequence
                blinkEngine.pause()
                overlayManager.showWarning(
                    secondsRemaining: settings.warningDuration,
                    snoozeOptions: settings.snoozeOptions,
                    onSnooze: { [weak self] duration in self?.snooze(seconds: duration) }
                )

            case .breaking:
                overlayManager.showBlackout(
                    secondsRemaining: settings.breakDuration,
                    breakDuration: settings.breakDuration,
                    useBlackout: settings.useBlackout
                )

            case .working:
                if overlayManager.isShowingOverlay {
                    // Break just ended — record completion, dismiss, reset blink timer
                    soundManager.playBreakEndSound()
                    overlayManager.dismiss()
                    try? await statsRepository.recordBreak(type: .completed)
                    await refreshStats()
                }
                // Reset blink timer for new work cycle
                blinkEngine.reset()

            default:
                break
            }
        }
    }
}
