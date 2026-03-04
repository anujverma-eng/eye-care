// SettingsView.swift
// EyeGuardian — Tabbed Settings Window

import SwiftUI

// MARK: - SettingsView

/// Tabbed settings window: Timer, Blink, Notifications, Pro, About.
struct SettingsView: View {

    // MARK: - Properties

    @Bindable var settings: AppSettings
    let soundManager: SoundManager
    let onApply: () -> Void

    @State private var showPaywall = false

    // MARK: - Body

    var body: some View {
        TabView {
            timerTab
                .tabItem { Label("Timer", systemImage: "timer") }

            blinkTab
                .tabItem { Label("Blink", systemImage: "eye.fill") }

            notificationsTab
                .tabItem { Label("Notifications", systemImage: "bell.fill") }

            proTab
                .tabItem { Label("Pro", systemImage: "star.fill") }

            aboutTab
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 500, height: 420)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    // MARK: - Timer Tab

    private var timerTab: some View {
        Form {
            Section("Work Interval") {
                settingsSlider(
                    value: Binding(
                        get: { Double(settings.workIntervalMinutes) },
                        set: { settings.workIntervalMinutes = Int($0) }
                    ),
                    range: 1...120,
                    unit: "min"
                )
            }

            Section("Break Duration") {
                settingsSlider(
                    value: Binding(
                        get: { Double(settings.breakDurationSeconds) },
                        set: { settings.breakDurationSeconds = Int($0) }
                    ),
                    range: 5...300,
                    unit: "sec"
                )
            }

            Section("Warning Duration") {
                settingsSlider(
                    value: Binding(
                        get: { Double(settings.warningDurationSeconds) },
                        set: { settings.warningDurationSeconds = Int($0) }
                    ),
                    range: 3...30,
                    unit: "sec"
                )
            }

            Section("Snooze Options") {
                HStack {
                    TextField("Snooze 1", value: Binding(
                        get: { settings.snoozeOption1Minutes },
                        set: { settings.snoozeOption1Minutes = $0 }
                    ), format: .number)
                    .frame(width: 60)
                    Text("min")

                    TextField("Snooze 2", value: Binding(
                        get: { settings.snoozeOption2Minutes },
                        set: { settings.snoozeOption2Minutes = $0 }
                    ), format: .number)
                    .frame(width: 60)
                    Text("min")

                    TextField("Snooze 3", value: Binding(
                        get: { settings.snoozeOption3Minutes },
                        set: { settings.snoozeOption3Minutes = $0 }
                    ), format: .number)
                    .frame(width: 60)
                    Text("min")
                }
            }

            Section("Overlay Style") {
                Picker("Style", selection: Binding(
                    get: { settings.overlayStyle },
                    set: { settings.overlayStyle = $0 }
                )) {
                    ForEach(OverlayStyle.allCases, id: \.self) { style in
                        Text(style.displayName).tag(style)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                Toggle("Sound effects", isOn: Binding(
                    get: { settings.soundEnabled },
                    set: { settings.soundEnabled = $0 }
                ))
            }

            Section {
                Button("Apply & Restart Timer") {
                    onApply()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .formStyle(.grouped)
        .padding(EGSpacing.md)
    }

    // MARK: - Blink Tab

    private var blinkTab: some View {
        Form {
            Section {
                Toggle("Enable Blink Reminders", isOn: Binding(
                    get: { settings.blinkRemindersEnabled },
                    set: { settings.blinkRemindersEnabled = $0 }
                ))
            }

            Section("Interval") {
                settingsSlider(
                    value: Binding(
                        get: { Double(settings.blinkIntervalMinutes) },
                        set: { settings.blinkIntervalMinutes = Int($0) }
                    ),
                    range: 1...10,
                    unit: "min"
                )
            }

            Section("Visual Style") {
                Picker("Style", selection: Binding(
                    get: { settings.blinkVisualStyle },
                    set: { settings.blinkVisualStyle = $0 }
                )) {
                    ForEach(BlinkReminderStyle.allCases, id: \.self) { style in
                        Label(style.displayName, systemImage: style.sfSymbol)
                            .tag(style)
                    }
                }
                .pickerStyle(.radioGroup)
            }

            Section("Audio") {
                Picker("Sound", selection: Binding(
                    get: { settings.blinkAudioStyle },
                    set: { settings.blinkAudioStyle = $0 }
                )) {
                    ForEach(BlinkAudioStyle.allCases, id: \.self) { style in
                        Text(style.displayName).tag(style)
                    }
                }
            }

            Section {
                Button("Apply & Restart Timer") {
                    onApply()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .formStyle(.grouped)
        .padding(EGSpacing.md)
    }

    // MARK: - Notifications Tab

    private var notificationsTab: some View {
        Form {
            Section("Sound Effects") {
                Toggle("Enable sounds", isOn: Binding(
                    get: { settings.soundEnabled },
                    set: { settings.soundEnabled = $0 }
                ))

                Button("Test Break Start Sound") {
                    soundManager.playBreakStart()
                }
                Button("Test Break End Sound") {
                    soundManager.playBreakEnd()
                }
            }
        }
        .formStyle(.grouped)
        .padding(EGSpacing.md)
    }

    // MARK: - Pro Tab

    private var proTab: some View {
        VStack(spacing: EGSpacing.lg) {
            if EntitlementManager.shared.isPremium {
                proSettingsContent
            } else {
                proLockedView
            }
        }
        .padding(EGSpacing.lg)
    }

    private var proLockedView: some View {
        VStack(spacing: EGSpacing.lg) {
            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 48))
                .foregroundStyle(EGColor.proAccent)

            Text("EyeGuardian Pro")
                .font(.title2.bold())
                .foregroundStyle(EGColor.textPrimary)

            Text("Unlock smart meeting detection, eye exercises, advanced stats, and more.")
                .font(.body)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)

            Button("Upgrade to Pro") {
                showPaywall = true
            }
            .buttonStyle(.borderedProminent)
            .tint(EGColor.proAccent)

            Spacer()
        }
    }

    private var proSettingsContent: some View {
        Form {
            Section("Smart Meeting Detection") {
                Toggle("Auto-detect meetings", isOn: Binding(
                    get: { settings.smartMeetingEnabled },
                    set: { settings.smartMeetingEnabled = $0 }
                ))
            }

            Section("Idle Detection") {
                Toggle("Pause when idle", isOn: Binding(
                    get: { settings.idleDetectionEnabled },
                    set: { settings.idleDetectionEnabled = $0 }
                ))
                settingsSlider(
                    value: Binding(
                        get: { Double(settings.idleThresholdMinutes) },
                        set: { settings.idleThresholdMinutes = Int($0) }
                    ),
                    range: 1...15,
                    unit: "min"
                )
            }

            Section("Eye Exercises") {
                Toggle("Enable exercises", isOn: Binding(
                    get: { settings.eyeExercisesEnabled },
                    set: { settings.eyeExercisesEnabled = $0 }
                ))
                settingsSlider(
                    value: Binding(
                        get: { Double(settings.exerciseIntervalMinutes) },
                        set: { settings.exerciseIntervalMinutes = Int($0) }
                    ),
                    range: 30...240,
                    unit: "min"
                )
            }

            Section("Schedule Mode") {
                Toggle("Active hours only", isOn: Binding(
                    get: { settings.scheduleModeEnabled },
                    set: { settings.scheduleModeEnabled = $0 }
                ))
            }

            Section("Apple Health") {
                Toggle("Sync to Apple Health", isOn: Binding(
                    get: { settings.healthSyncEnabled },
                    set: { settings.healthSyncEnabled = $0 }
                ))
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - About Tab

    private var aboutTab: some View {
        VStack(spacing: EGSpacing.lg) {
            Spacer()

            Image(systemName: "eye.fill")
                .font(.system(size: 48))
                .foregroundStyle(EGColor.accent)

            Text("EyeGuardian")
                .font(.title.bold())
                .foregroundStyle(EGColor.textPrimary)

            Text("Version 1.2.0")
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)

            VStack(spacing: EGSpacing.sm) {
                Link("Rate on App Store", destination: URL(string: "https://apps.apple.com")!)
                Link("Send Feedback", destination: URL(string: "mailto:feedback@eyeguardian.app")!)

                Button("Restore Purchase") {
                    Task { await EntitlementManager.shared.restore() }
                }
                .buttonStyle(.link)
            }
            .font(.body)

            Spacer()
        }
        .padding(EGSpacing.lg)
    }

    // MARK: - Slider Helper

    private func settingsSlider(value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        HStack {
            Slider(value: value, in: range, step: 1)
                .tint(EGColor.accent)
            Text("\(Int(value.wrappedValue)) \(unit)")
                .font(.caption.monospaced())
                .foregroundStyle(EGColor.textSecondary)
                .frame(width: 60, alignment: .trailing)
        }
    }
}
