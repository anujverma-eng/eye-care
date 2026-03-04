// SettingsView.swift
// EyeGuardian – Presentation/Settings

import SwiftUI

// MARK: - SettingsView

/// Preferences panel accessible from the menu bar popover.
/// Opens as a separate window (not a sheet) to avoid dismiss-on-toggle bugs.
struct SettingsView: View {

    @Bindable var settings: AppSettings
    var soundManager: SoundManager?
    var onApply: (() -> Void)?
    @Environment(\.dismiss) private var dismiss

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            Form {
                timerSection
                breakSection
                snoozeSection
                soundSection
                blinkRemindersSection
            }
            .formStyle(.grouped)
        }
        .frame(width: 440, height: 600)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Settings")
                .font(.headline)
            Spacer()
            Button("Done") {
                onApply?()
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding()
    }

    // MARK: - Timer Section

    private var timerSection: some View {
        Section("Timer") {
            HStack {
                Text("Work Interval")
                Spacer()
                Text(formatDuration(settings.workInterval))
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
            Slider(
                value: Binding(
                    get: { Double(settings.workInterval) },
                    set: { settings.workInterval = Int($0) }
                ),
                in: 60...7200,
                step: 60
            )

            HStack {
                Text("Warning Duration")
                Spacer()
                Text("\(settings.warningDuration) sec")
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
            Slider(
                value: Binding(
                    get: { Double(settings.warningDuration) },
                    set: { settings.warningDuration = Int($0) }
                ),
                in: 3...15,
                step: 1
            )
        }
    }

    // MARK: - Break Section

    private var breakSection: some View {
        Section("Break") {
            HStack {
                Text("Break Duration")
                Spacer()
                Text("\(settings.breakDuration) sec")
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
            Slider(
                value: Binding(
                    get: { Double(settings.breakDuration) },
                    set: { settings.breakDuration = Int($0) }
                ),
                in: 5...120,
                step: 5
            )

            Picker("Break Style", selection: Binding(
                get: { settings.useBlackout },
                set: { settings.useBlackout = $0 }
            )) {
                Text("Full Blackout").tag(true)
                Text("Blur Effect").tag(false)
            }
            .pickerStyle(.segmented)
        }
    }

    // MARK: - Snooze Section

    private var snoozeSection: some View {
        Section("Snooze Options") {
            Text("Available: \(snoozeLabels)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Sound Section

    private var soundSection: some View {
        Section("Sound") {
            Toggle("Play audio cues on break start/end", isOn: Binding(
                get: { settings.soundEnabled },
                set: { settings.soundEnabled = $0 }
            ))
        }
    }

    // MARK: - Blink Reminders Section

    private var blinkRemindersSection: some View {
        Section {
            Toggle("Enable Blink Reminders", isOn: Binding(
                get: { settings.blinkRemindersEnabled },
                set: { settings.blinkRemindersEnabled = $0 }
            ))

            if settings.blinkRemindersEnabled {
                // Interval
                HStack {
                    Text("Reminder Interval")
                    Spacer()
                    Text(formatBlinkInterval(settings.blinkInterval))
                        .foregroundStyle(.secondary)
                        .font(.system(.body, design: .monospaced))
                }
                Slider(
                    value: Binding(
                        get: { Double(settings.blinkInterval) },
                        set: { settings.blinkInterval = Int($0) }
                    ),
                    in: 10...600,
                    step: 10
                )

                // Visual Style Picker
                Picker("Visual Style", selection: Binding(
                    get: { settings.blinkReminderStyle },
                    set: { settings.blinkReminderStyle = $0 }
                )) {
                    ForEach(BlinkReminderStyle.allCases, id: \.self) { style in
                        Label(style.displayName, systemImage: style.iconName)
                            .tag(style)
                    }
                }

                // Audio
                Toggle("Play audio cue", isOn: Binding(
                    get: { settings.blinkAudioEnabled },
                    set: { settings.blinkAudioEnabled = $0 }
                ))

                if settings.blinkAudioEnabled {
                    Picker("Audio Cue", selection: Binding(
                        get: { settings.blinkAudioCue },
                        set: { newCue in
                            settings.blinkAudioCue = newCue
                            soundManager?.previewBlinkSound(cue: newCue)
                        }
                    )) {
                        ForEach(BlinkAudioCue.allCases, id: \.self) { cue in
                            Text(cue.displayName).tag(cue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
        } header: {
            Label("Blink Reminders", systemImage: "eye.circle.fill")
        }
    }

    // MARK: - Helpers

    private var snoozeLabels: String {
        settings.snoozeOptions.map { "\($0 / 60) min" }.joined(separator: ", ")
    }

    /// Formats a duration in seconds into a human-readable string.
    /// Below 60s: "30 sec", 60s and above: "2 min", etc.
    private func formatDuration(_ seconds: Int) -> String {
        if seconds < 60 {
            return "\(seconds) sec"
        } else {
            return "\(seconds / 60) min"
        }
    }

    /// Formats the blink interval: below 60s shows seconds, 60+ shows minutes.
    private func formatBlinkInterval(_ seconds: Int) -> String {
        if seconds < 60 {
            return "\(seconds) sec"
        } else {
            let mins = seconds / 60
            let secs = seconds % 60
            if secs == 0 {
                return "\(mins) min"
            } else {
                return "\(mins)m \(secs)s"
            }
        }
    }
}
