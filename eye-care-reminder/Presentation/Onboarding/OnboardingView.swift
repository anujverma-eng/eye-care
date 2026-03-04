// OnboardingView.swift
// EyeGuardian – Presentation/Onboarding

import SwiftUI

// MARK: - OnboardingView

/// 5-step onboarding flow shown on first launch.
/// Guides the user through permissions, configuration, and starting the timer.
struct OnboardingView: View {

    @Bindable var settings: AppSettings
    @Bindable var permissionsManager: PermissionsManager
    let onComplete: () -> Void

    @State private var currentStep = 0

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Step Indicators
            stepIndicators
                .padding(.top, 20)

            Divider()
                .padding(.top, 12)

            // Page Content
            TabView(selection: $currentStep) {
                welcomeStep.tag(0)
                accessibilityStep.tag(1)
                notificationStep.tag(2)
                configurationStep.tag(3)
                readyStep.tag(4)
            }
            .tabViewStyle(.automatic)

            Divider()

            // Navigation
            navigationButtons
                .padding(16)
        }
        .frame(width: 520, height: 480)
        .onAppear {
            permissionsManager.checkAccessibility()
            Task { await permissionsManager.checkNotifications() }
        }
    }

    // MARK: - Step Indicators

    private var stepIndicators: some View {
        HStack(spacing: 8) {
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(index <= currentStep ? Color.accentColor : Color.secondary.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut, value: currentStep)
            }
        }
    }

    // MARK: - Step 1: Welcome

    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "eye.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.accentColor)

            Text("Welcome to EyeGuardian")
                .font(.system(size: 28, weight: .bold, design: .rounded))

            Text("Protect your eyes with the **20-20-20-20 rule**:\nEvery **20 minutes**, look at something **20 feet** away\nfor **20 seconds**, and blink **20 times**.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 400)

            Text("EyeGuardian enforces this with gentle reminders\nand a forced break screen you can't ignore.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.tertiary)

            Spacer()
        }
        .padding()
    }

    // MARK: - Step 2: Accessibility

    private var accessibilityStep: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: permissionsManager.isAccessibilityGranted
                  ? "checkmark.shield.fill" : "shield.lefthalf.filled")
                .font(.system(size: 48))
                .foregroundStyle(permissionsManager.isAccessibilityGranted ? .green : .orange)
                .contentTransition(.symbolEffect(.replace))

            Text("Accessibility Permission")
                .font(.title2.bold())

            Text("To show break reminders over all apps (including full-screen),\nEyeGuardian needs Accessibility access.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 400)

            if permissionsManager.isAccessibilityGranted {
                Label("Permission Granted", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.headline)
            } else {
                Button {
                    permissionsManager.requestAccessibility()
                } label: {
                    Label("Open System Settings", systemImage: "gear")
                        .padding(.horizontal, 8)
                }
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Step 3: Notifications

    private var notificationStep: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: permissionsManager.isNotificationGranted
                  ? "bell.badge.fill" : "bell.fill")
                .font(.system(size: 48))
                .foregroundStyle(permissionsManager.isNotificationGranted ? .green : .blue)
                .contentTransition(.symbolEffect(.replace))

            Text("Notification Permission")
                .font(.title2.bold())

            Text("Optional: Enable notifications for audio/banner alerts\nwhen breaks start. You can skip this if you prefer silent mode.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 400)

            if permissionsManager.isNotificationGranted {
                Label("Notifications Enabled", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.headline)
            } else {
                HStack(spacing: 12) {
                    Button("Skip") {
                        currentStep = 3
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)

                    Button {
                        Task { await permissionsManager.requestNotifications() }
                    } label: {
                        Label("Enable Notifications", systemImage: "bell.badge")
                    }
                    .controlSize(.large)
                    .buttonStyle(.borderedProminent)
                }
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Step 4: Configuration

    private var configurationStep: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Configure Your Timer")
                    .font(.title2.bold())
                    .padding(.top, 16)

                GroupBox("Work Interval") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(settings.workInterval / 60) minutes")
                            .font(.system(.body, design: .monospaced))
                        Slider(
                            value: Binding(
                                get: { Double(settings.workInterval) },
                                set: { settings.workInterval = Int($0) }
                            ),
                            in: 60...7200,
                            step: 60
                        )
                    }
                    .padding(4)
                }

                GroupBox("Break Duration") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(settings.breakDuration) seconds")
                            .font(.system(.body, design: .monospaced))
                        Slider(
                            value: Binding(
                                get: { Double(settings.breakDuration) },
                                set: { settings.breakDuration = Int($0) }
                            ),
                            in: 5...120,
                            step: 5
                        )
                    }
                    .padding(4)
                }

                GroupBox("Break Style") {
                    Picker("Overlay Type", selection: Binding(
                        get: { settings.useBlackout },
                        set: { settings.useBlackout = $0 }
                    )) {
                        Text("Full Blackout").tag(true)
                        Text("Blur Effect").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .padding(4)
                }

                GroupBox("Sound") {
                    Toggle("Play audio cues", isOn: Binding(
                        get: { settings.soundEnabled },
                        set: { settings.soundEnabled = $0 }
                    ))
                    .padding(4)
                }
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Step 5: Ready

    private var readyStep: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(.green)

            Text("You're All Set!")
                .font(.system(size: 28, weight: .bold, design: .rounded))

            VStack(alignment: .leading, spacing: 8) {
                summaryRow("Work interval", value: "\(settings.workInterval / 60) min")
                summaryRow("Break duration", value: "\(settings.breakDuration) sec")
                summaryRow("Break style", value: settings.useBlackout ? "Blackout" : "Blur")
                summaryRow("Sound", value: settings.soundEnabled ? "On" : "Off")
            }
            .padding()
            .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 12))

            Button {
                settings.hasCompletedOnboarding = true
                onComplete()
            } label: {
                Text("Start Protecting My Eyes")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
            }
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
            .tint(.green)

            Spacer()
        }
        .padding()
    }

    private func summaryRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced, weight: .medium))
        }
    }

    // MARK: - Navigation

    private var navigationButtons: some View {
        HStack {
            if currentStep > 0 {
                Button("Back") {
                    withAnimation { currentStep -= 1 }
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            if currentStep < 4 {
                Button("Next") {
                    withAnimation { currentStep += 1 }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}
