// MenuBarPopoverView.swift
// EyeGuardian — Main Menu Bar Popover Panel

import SwiftUI

// MARK: - MenuBarPopoverView

/// Dark frosted glass popover displayed when clicking the menu bar icon.
struct MenuBarPopoverView: View {

    // MARK: - Properties

    @Bindable var viewModel: MenuBarViewModel
    @Environment(\.openWindow) private var openWindow
    @State private var showOnboarding = false
    @State private var showPaywall = false

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            headerRow
            Divider().opacity(0.3).padding(.horizontal, EGSpacing.sm)
            timerSection
            complianceRow
            Divider().opacity(0.3).padding(.horizontal, EGSpacing.sm)
            quickActionsRow
            Divider().opacity(0.3).padding(.horizontal, EGSpacing.sm)
            statsRow
            Divider().opacity(0.3).padding(.horizontal, EGSpacing.sm)
            footerRow
        }
        .padding(EGSpacing.md)
        .background(EGColor.background)
        .onAppear {
            // Show onboarding on first launch
            if !viewModel.settings.hasCompletedOnboarding {
                showOnboarding = true
            }
            viewModel.refreshTodayStats()
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView(
                settings: viewModel.settings,
                permissionsManager: viewModel.permissionsManager,
                onComplete: {
                    showOnboarding = false
                    viewModel.startTimer()
                }
            )
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack {
            Image(systemName: "eye.fill")
                .font(.title3)
                .foregroundStyle(EGColor.accent)

            Text("EyeGuardian")
                .font(EGFont.title)
                .foregroundStyle(EGColor.textPrimary)

            Spacer()

            Button {
                openWindow(id: "settings")
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundStyle(EGColor.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, EGSpacing.sm)
    }

    // MARK: - Timer Ring Section

    private var timerSection: some View {
        VStack(spacing: EGSpacing.sm) {
            RingTimerView(
                progress: viewModel.timerProgress,
                color: EGColor.ringColor(for: viewModel.currentPhase),
                size: EGLayout.ringSize,
                label: viewModel.formattedTime
            )

            Text(viewModel.stateLabel)
                .font(.headline)
                .foregroundStyle(
                    viewModel.isMeetingMode
                        ? EGColor.complianceAmber
                        : EGColor.textSecondary
                )

            if viewModel.isMeetingMode {
                meetingModeIndicator
            }

            // Start / Stop button
            if viewModel.currentPhase == .idle && !viewModel.isMeetingMode {
                Button("Start Timer") {
                    viewModel.startTimer()
                }
                .buttonStyle(.borderedProminent)
                .tint(EGColor.accent)
                .controlSize(.regular)
                .padding(.top, EGSpacing.xs)
            }
        }
        .padding(.vertical, EGSpacing.md)
    }

    // MARK: - Meeting Mode Indicator

    private var meetingModeIndicator: some View {
        HStack(spacing: EGSpacing.xs) {
            Circle()
                .fill(EGColor.complianceAmber)
                .frame(width: 8, height: 8)
            Text("Meeting Mode — Paused")
                .font(.caption)
                .foregroundStyle(EGColor.complianceAmber)
        }
    }

    // MARK: - Compliance Bar

    private var complianceRow: some View {
        VStack(alignment: .leading, spacing: EGSpacing.xs) {
            HStack {
                Text("Today: \(Int(viewModel.compliancePercentage))% compliance")
                    .font(.caption)
                    .foregroundStyle(EGColor.textSecondary)
                Spacer()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(EGColor.surface)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(EGColor.complianceColor(for: viewModel.compliancePercentage))
                        .frame(
                            width: geo.size.width * CGFloat(viewModel.compliancePercentage / 100),
                            height: 6
                        )
                        .animation(.easeInOut, value: viewModel.compliancePercentage)
                }
            }
            .frame(height: 6)
        }
        .padding(.vertical, EGSpacing.sm)
    }

    // MARK: - Quick Actions

    private var quickActionsRow: some View {
        HStack(spacing: EGSpacing.lg) {
            // Pause / Resume
            Button {
                if viewModel.currentPhase == .idle {
                    viewModel.startTimer()
                } else {
                    viewModel.pauseTimer()
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: viewModel.currentPhase == .idle ? "play.fill" : "pause.fill")
                        .font(.title2)
                    Text(viewModel.currentPhase == .idle ? "Start" : "Pause")
                        .font(.caption2)
                }
                .foregroundStyle(EGColor.textPrimary)
            }
            .buttonStyle(.plain)

            // Meeting Mode
            Button {
                viewModel.toggleMeetingMode()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: viewModel.isMeetingMode ? "person.fill.checkmark" : "person.fill.badge.minus")
                        .font(.title2)
                    Text("Meeting")
                        .font(.caption2)
                }
                .foregroundStyle(
                    viewModel.isMeetingMode ? EGColor.complianceAmber : EGColor.textPrimary
                )
            }
            .buttonStyle(.plain)

            // Skip
            Button {
                if viewModel.currentPhase == .breaking {
                    viewModel.skipBreak()
                } else {
                    viewModel.skipToBreak()
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "forward.fill")
                        .font(.title2)
                    Text(viewModel.currentPhase == .breaking ? "Skip" : "Break")
                        .font(.caption2)
                }
                .foregroundStyle(EGColor.textPrimary)
            }
            .buttonStyle(.plain)

            // Upgrade Pro
            if !EntitlementManager.shared.isPremium {
                Button {
                    showPaywall = true
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.title2)
                        Text("Pro")
                            .font(.caption2)
                    }
                    .foregroundStyle(EGColor.proAccent)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, EGSpacing.md)
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        Button {
            openWindow(id: "stats")
        } label: {
            HStack {
                Text("🔥 \(viewModel.todayBreaksCompleted) breaks · \(viewModel.todayBreaksSnoozed) snoozed · \(viewModel.todayBlinkReminders) blinks")
                    .font(.caption)
                    .foregroundStyle(EGColor.textSecondary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(EGColor.textSecondary.opacity(0.5))
            }
        }
        .buttonStyle(.plain)
        .padding(.vertical, EGSpacing.sm)
    }

    // MARK: - Footer

    private var footerRow: some View {
        HStack {
            Button("Statistics") {
                openWindow(id: "stats")
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(EGColor.accent)

            Spacer()

            Button("Settings") {
                openWindow(id: "settings")
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(EGColor.accent)

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(EGColor.destructive)
        }
        .padding(.top, EGSpacing.sm)
    }
}
