// OnboardingView.swift
// EyeGuardian — Multi-Step Onboarding Wizard

import SwiftUI

// MARK: - OnboardingView

/// 5-step animated wizard shown on first launch.
struct OnboardingView: View {

    // MARK: - Properties

    let settings: AppSettings
    let permissionsManager: PermissionsManager
    let onComplete: () -> Void

    @State private var currentStep = 0
    @State private var selectedPreset: TimerPreset = .standard

    private let totalSteps = 5

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            progressDots
            stepContent
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentStep)
        }
        .frame(width: 480, height: 520)
        .background(EGColor.background)
    }

    // MARK: - Progress Dots

    private var progressDots: some View {
        HStack(spacing: EGSpacing.sm) {
            ForEach(0..<totalSteps, id: \.self) { index in
                Circle()
                    .fill(index <= currentStep ? EGColor.accent : EGColor.surface)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.top, EGSpacing.lg)
    }

    // MARK: - Step Content

    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 0: welcomeStep
        case 1: accessibilityStep
        case 2: notificationsStep
        case 3: configureStep
        case 4: readyStep
        default: readyStep
        }
    }

    // MARK: - Step 1: Welcome

    private var welcomeStep: some View {
        VStack(spacing: EGSpacing.lg) {
            Spacer()

            Image(systemName: "eye.fill")
                .font(.system(size: 72))
                .foregroundStyle(EGColor.accent)
                .symbolEffect(.pulse)

            Text("Protect Your Eyes, Build a Habit")
                .font(.title.bold())
                .foregroundStyle(EGColor.textPrimary)
                .multilineTextAlignment(.center)

            Text("Every 20 minutes, take a 20-second break.\nLook 20 feet away and blink 20 times.\nThe 20-20-20-20 rule.")
                .font(.body)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            primaryButton("Get Started →") {
                currentStep = 1
            }
        }
        .padding(EGSpacing.xl)
    }

    // MARK: - Step 2: Accessibility Permission

    private var accessibilityStep: some View {
        VStack(spacing: EGSpacing.lg) {
            Spacer()

            Image(systemName: "shield.checkered")
                .font(.system(size: 64))
                .foregroundStyle(EGColor.accent)

            Text("One Permission Needed")
                .font(.title2.bold())
                .foregroundStyle(EGColor.textPrimary)

            Text("To show break reminders above ALL apps — including fullscreen — we need Accessibility access.")
                .font(.body)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)

            Button("Open System Settings") {
                permissionsManager.requestAccessibility()
                permissionsManager.startPolling()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            HStack(spacing: EGSpacing.sm) {
                Circle()
                    .fill(permissionsManager.isAccessibilityGranted ? .green : .gray)
                    .frame(width: 10, height: 10)
                Text(permissionsManager.isAccessibilityGranted ? "✓ Granted" : "Not granted")
                    .font(.caption)
                    .foregroundStyle(EGColor.textSecondary)
            }

            Spacer()

            HStack {
                Button("Skip for now") {
                    currentStep = 2
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)

                Spacer()

                primaryButton("Continue →") {
                    permissionsManager.stopPolling()
                    currentStep = 2
                }
            }
        }
        .padding(EGSpacing.xl)
        .onAppear {
            permissionsManager.checkAccessibility()
        }
    }

    // MARK: - Step 3: Notifications

    private var notificationsStep: some View {
        VStack(spacing: EGSpacing.lg) {
            Spacer()

            Image(systemName: "bell.fill")
                .font(.system(size: 64))
                .foregroundStyle(EGColor.accent)

            Text("Optional: Sound Alerts")
                .font(.title2.bold())
                .foregroundStyle(EGColor.textPrimary)

            Text("Get audio cues when breaks start and end.")
                .font(.body)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)

            Toggle("Enable sounds", isOn: Binding(
                get: { settings.soundEnabled },
                set: { settings.soundEnabled = $0 }
            ))
            .toggleStyle(.switch)
            .tint(EGColor.accent)

            Spacer()

            HStack {
                Button("Skip") {
                    settings.soundEnabled = false
                    currentStep = 3
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)

                Spacer()

                primaryButton("Continue →") {
                    currentStep = 3
                }
            }
        }
        .padding(EGSpacing.xl)
    }

    // MARK: - Step 4: Configure Timer

    private var configureStep: some View {
        VStack(spacing: EGSpacing.lg) {
            Text("Configure Your Timer")
                .font(.title2.bold())
                .foregroundStyle(EGColor.textPrimary)

            // Preset buttons
            HStack(spacing: EGSpacing.sm) {
                ForEach(TimerPreset.allCases, id: \.self) { preset in
                    Button {
                        selectedPreset = preset
                        if preset != .custom {
                            settings.workIntervalMinutes = preset.workInterval
                            settings.breakDurationSeconds = preset.breakDuration
                        }
                    } label: {
                        Text(preset.displayName)
                            .font(.caption.bold())
                            .padding(.horizontal, EGSpacing.md)
                            .padding(.vertical, EGSpacing.sm)
                            .background(
                                selectedPreset == preset ? EGColor.accent : EGColor.surface,
                                in: Capsule()
                            )
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(alignment: .leading, spacing: EGSpacing.md) {
                sliderRow(
                    title: "Work interval",
                    value: Binding(
                        get: { Double(settings.workIntervalMinutes) },
                        set: { settings.workIntervalMinutes = Int($0) }
                    ),
                    range: 1...120,
                    unit: "min"
                )

                sliderRow(
                    title: "Break duration",
                    value: Binding(
                        get: { Double(settings.breakDurationSeconds) },
                        set: { settings.breakDurationSeconds = Int($0) }
                    ),
                    range: 5...300,
                    unit: "sec"
                )

                sliderRow(
                    title: "Default snooze",
                    value: Binding(
                        get: { Double(settings.snoozeOption1Minutes) },
                        set: { settings.snoozeOption1Minutes = Int($0) }
                    ),
                    range: 1...15,
                    unit: "min"
                )
            }

            Text("You'll take a break every \(settings.workIntervalMinutes) minutes for \(settings.breakDurationSeconds) seconds")
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            primaryButton("Continue →") {
                currentStep = 4
            }
        }
        .padding(EGSpacing.xl)
    }

    // MARK: - Step 5: Ready

    private var readyStep: some View {
        VStack(spacing: EGSpacing.lg) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)
                .symbolEffect(.bounce)

            Text("You're All Set!")
                .font(.title.bold())
                .foregroundStyle(EGColor.textPrimary)

            // Summary card
            VStack(spacing: EGSpacing.sm) {
                summaryItem("Work interval", "\(settings.workIntervalMinutes) min")
                summaryItem("Break duration", "\(settings.breakDurationSeconds) sec")
                summaryItem("Sounds", settings.soundEnabled ? "On" : "Off")
            }
            .padding(EGSpacing.md)
            .background(EGColor.surface, in: RoundedRectangle(cornerRadius: 12))

            Spacer()

            primaryButton("Start Protecting My Eyes 👁") {
                settings.hasCompletedOnboarding = true
                onComplete()
            }
        }
        .padding(EGSpacing.xl)
    }

    // MARK: - Helpers

    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, EGSpacing.md)
                .background(EGColor.accent, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: EGSpacing.xs) {
            HStack {
                Text(title)
                    .font(.body)
                    .foregroundStyle(EGColor.textPrimary)
                Spacer()
                Text("\(Int(value.wrappedValue)) \(unit)")
                    .font(.caption.monospaced())
                    .foregroundStyle(EGColor.textSecondary)
            }
            Slider(value: value, in: range, step: 1)
                .tint(EGColor.accent)
        }
    }

    private func summaryItem(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.body)
                .foregroundStyle(EGColor.textSecondary)
            Spacer()
            Text(value)
                .font(.body.bold())
                .foregroundStyle(EGColor.textPrimary)
        }
    }
}
