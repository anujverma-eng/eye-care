// MenuBarViewModel.swift
// EyeGuardian — Central Coordinator ViewModel

import Foundation
import SwiftUI
import SwiftData

// MARK: - MenuBarViewModel

/// Central coordinator: owns all services, implements timer delegates,
/// manages menu bar state, and connects UI to business logic.
@MainActor @Observable
final class MenuBarViewModel: TimerEngineDelegate, BlinkReminderDelegate {

    // MARK: - Services

    let settings: AppSettings
    let overlayManager = OverlayManager()
    let soundManager = SoundManager()
    let permissionsManager = PermissionsManager()
    let blinkEngine = BlinkReminderEngine()
    private let timerEngine: TimerEngine

    // MARK: - SwiftData

    let modelContainer: ModelContainer

    // MARK: - UI State

    private(set) var currentPhase: TimerPhase = .idle
    private(set) var secondsRemaining: Int = 0
    private(set) var isMeetingMode: Bool = false
    private(set) var todayBreaksCompleted: Int = 0
    private(set) var todayBreaksSnoozed: Int = 0
    private(set) var todayBlinkReminders: Int = 0
    private(set) var compliancePercentage: Double = 0

    // MARK: - Formatted Display

    var formattedTime: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var menuBarIcon: String {
        if isMeetingMode { return "eye.slash.fill" }
        switch currentPhase {
        case .idle:     return "eye.fill"
        case .working:  return "eye.fill"
        case .warning:  return "exclamationmark.triangle.fill"
        case .breaking: return "eye.slash.fill"
        }
    }

    var stateLabel: String {
        if isMeetingMode { return "Meeting" }
        switch currentPhase {
        case .idle:     return "Paused"
        case .working:  return "Working"
        case .warning:  return "Warning"
        case .breaking: return "On Break"
        }
    }

    var timerProgress: Double {
        let total: Double
        switch currentPhase {
        case .idle:     return 0
        case .working:  total = Double(settings.workIntervalSeconds)
        case .warning:  total = Double(settings.warningDurationSeconds)
        case .breaking: total = Double(settings.breakDurationSeconds)
        }
        guard total > 0 else { return 0 }
        return 1.0 - (Double(secondsRemaining) / total)
    }

    // MARK: - Init

    init(settings: AppSettings, modelContainer: ModelContainer) {
        self.settings = settings
        self.modelContainer = modelContainer
        self.isMeetingMode = settings.meetingModeActive

        self.timerEngine = TimerEngine(
            workInterval: settings.workIntervalSeconds,
            warningDuration: settings.warningDurationSeconds,
            breakDuration: settings.breakDurationSeconds
        )

        blinkEngine.intervalSeconds = settings.blinkIntervalSeconds
        blinkEngine.delegate = self

        Task { await timerEngine.setDelegate(self) }
    }

    // MARK: - Timer Control

    func startTimer() {
        guard !isMeetingMode else { return }
        Task { await timerEngine.start() }
        if settings.blinkRemindersEnabled {
            blinkEngine.start()
        }
        refreshTodayStats()
    }

    func stopTimer() {
        Task { await timerEngine.stop() }
        blinkEngine.stop()
        overlayManager.dismissAll()
    }

    func pauseTimer() {
        Task { await timerEngine.pause() }
        blinkEngine.pause()
        currentPhase = .idle
    }

    func resumeTimer() {
        guard !isMeetingMode else { return }
        Task { await timerEngine.resume() }
        if settings.blinkRemindersEnabled {
            blinkEngine.resume()
        }
    }

    func snooze(minutes: Int) {
        overlayManager.dismissWarning()
        Task { await timerEngine.snooze(minutes: minutes) }

        // Record snooze
        let context = ModelContext(modelContainer)
        let record = BreakRecord(
            type: "snoozed",
            snoozeDuration: minutes,
            workIntervalUsed: settings.workIntervalMinutes
        )
        context.insert(record)
        try? context.save()
        refreshTodayStats()
    }

    func skipToBreak() {
        Task { await timerEngine.skipToBreak() }
    }

    func skipBreak() {
        overlayManager.dismissBreak()
        Task { await timerEngine.skipBreak() }

        let context = ModelContext(modelContainer)
        let record = BreakRecord(type: "skipped", workIntervalUsed: settings.workIntervalMinutes)
        context.insert(record)
        try? context.save()
        refreshTodayStats()
    }

    // MARK: - Meeting Mode

    func toggleMeetingMode() {
        isMeetingMode.toggle()
        settings.meetingModeActive = isMeetingMode

        if isMeetingMode {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    // MARK: - Apply Settings & Restart

    func applySettingsAndRestart() {
        Task {
            await timerEngine.updateConfiguration(
                workInterval: settings.workIntervalSeconds,
                warningDuration: settings.warningDurationSeconds,
                breakDuration: settings.breakDurationSeconds
            )
        }
        blinkEngine.intervalSeconds = settings.blinkIntervalSeconds

        if currentPhase != .idle {
            stopTimer()
            startTimer()
        }
    }

    // MARK: - TimerEngineDelegate

    nonisolated func timerDidTick(secondsRemaining: Int, phase: TimerPhase) {
        Task { @MainActor [weak self] in
            self?.secondsRemaining = secondsRemaining
            self?.currentPhase = phase
        }
    }

    nonisolated func timerDidTransition(to phase: TimerPhase) {
        Task { @MainActor [weak self] in
            self?.currentPhase = phase
        }
    }

    nonisolated func timerDidRequestWarning() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.showWarningOverlay()
        }
    }

    nonisolated func timerDidRequestBreak() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.overlayManager.dismissWarning()
            self.showBreakOverlay()
            self.blinkEngine.reset()
            if self.settings.soundEnabled {
                self.soundManager.playBreakStart()
            }
        }
    }

    nonisolated func timerDidFinishBreak() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.overlayManager.dismissBreak()
            if self.settings.soundEnabled {
                self.soundManager.playBreakEnd()
            }

            // Record completion
            let context = ModelContext(self.modelContainer)
            let record = BreakRecord(
                type: "completed",
                workIntervalUsed: self.settings.workIntervalMinutes
            )
            context.insert(record)
            try? context.save()
            self.refreshTodayStats()
        }
    }

    // MARK: - BlinkReminderDelegate

    func blinkReminderDidFire() {
        guard !isMeetingMode else { return }

        // Show the blink reminder
        switch settings.blinkVisualStyle {
        case .banner:
            overlayManager.showBlink {
                BlinkBannerView()
            }
        case .flash:
            overlayManager.showFlash()
        case .animatedEye:
            overlayManager.showBlink {
                BlinkAnimatedEyeView()
            }
        }

        // Play audio if enabled
        if settings.blinkAudioStyle != .none {
            soundManager.playBlinkSound(settings.blinkAudioStyle)
        }

        // Record blink
        let context = ModelContext(modelContainer)
        let record = BlinkRecord(acknowledged: true)
        context.insert(record)
        try? context.save()
        todayBlinkReminders += 1
    }

    // MARK: - Overlay Display

    private func showWarningOverlay() {
        let snoozeOptions = settings.snoozeOptions
        overlayManager.showWarning {
            WarningOverlayView(
                secondsRemaining: self.secondsRemaining,
                snoozeOptions: snoozeOptions,
                onSnooze: { [weak self] minutes in
                    self?.snooze(minutes: minutes)
                }
            )
        }
    }

    private func showBreakOverlay() {
        overlayManager.showBreak(style: settings.overlayStyle) {
            BlackoutOverlayView(
                secondsRemaining: self.secondsRemaining,
                totalDuration: self.settings.breakDurationSeconds
            )
        }
    }

    // MARK: - Stats Helpers

    func refreshTodayStats() {
        let context = ModelContext(modelContainer)
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? .now

        let predicate = #Predicate<BreakRecord> {
            $0.date >= startOfDay && $0.date < endOfDay
        }
        let descriptor = FetchDescriptor<BreakRecord>(predicate: predicate)

        do {
            let records = try context.fetch(descriptor)
            todayBreaksCompleted = records.filter { $0.type == "completed" }.count
            todayBreaksSnoozed = records.filter { $0.type == "snoozed" }.count
            let total = records.count
            compliancePercentage = total > 0
                ? (Double(todayBreaksCompleted) / Double(total)) * 100
                : 100
        } catch {
            print("[MenuBarViewModel] Stats fetch error: \(error.localizedDescription)")
        }

        // Blink stats
        let blinkPredicate = #Predicate<BlinkRecord> {
            $0.date >= startOfDay && $0.date < endOfDay
        }
        let blinkDescriptor = FetchDescriptor<BlinkRecord>(predicate: blinkPredicate)
        do {
            let blinkRecords = try context.fetch(blinkDescriptor)
            todayBlinkReminders = blinkRecords.count
        } catch {
            print("[MenuBarViewModel] Blink stats fetch error: \(error.localizedDescription)")
        }
    }
}
