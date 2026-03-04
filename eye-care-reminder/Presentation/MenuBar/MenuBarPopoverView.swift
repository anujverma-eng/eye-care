// MenuBarPopoverView.swift
// EyeGuardian – Presentation/MenuBar

import SwiftUI

// MARK: - MenuBarPopoverView

/// The main popover shown when clicking the menu bar icon.
/// Uses `openWindow` for Settings and Stats to avoid sheet-dismiss bugs in MenuBarExtra.
struct MenuBarPopoverView: View {

    @Bindable var viewModel: MenuBarViewModel

    @Environment(\.openWindow) private var openWindow

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            headerSection
            Divider()
            controlsSection
            Divider()
            statsPreview
            Divider()
            footerSection
        }
        .frame(width: 280)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: viewModel.menuBarIcon)
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(iconColor)
                .contentTransition(.symbolEffect(.replace))

            Text(viewModel.formattedTime)
                .font(.system(size: 36, weight: .ultraLight, design: .monospaced))
                .foregroundStyle(.primary)

            Text(stateLabel)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Controls

    private var controlsSection: some View {
        VStack(spacing: 6) {
            if !viewModel.isTimerActive {
                startButton
            } else {
                meetingModeToggle
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var startButton: some View {
        Button {
            viewModel.startTimer()
        } label: {
            Label("Start Timer", systemImage: "play.fill")
                .frame(maxWidth: .infinity)
        }
        .controlSize(.large)
        .buttonStyle(.borderedProminent)
        .tint(.accentColor)
    }

    private var meetingModeToggle: some View {
        Toggle(isOn: Binding(
            get: { viewModel.isMeetingMode },
            set: { _ in viewModel.toggleMeetingMode() }
        )) {
            Label(
                viewModel.isMeetingMode ? "Meeting Mode On" : "Meeting Mode",
                systemImage: viewModel.isMeetingMode ? "eye.slash.fill" : "person.2.fill"
            )
        }
        .toggleStyle(.switch)
        .tint(.orange)
    }

    // MARK: - Stats Preview

    private var statsPreview: some View {
        HStack {
            statPill(
                icon: "checkmark.circle.fill",
                value: "\(viewModel.todayStats.breaksTaken)",
                label: "Breaks",
                color: .green
            )
            Spacer()
            statPill(
                icon: "eye.fill",
                value: "\(viewModel.todayStats.blinksShown)",
                label: "Blinks",
                color: .cyan
            )
            Spacer()
            statPill(
                icon: "clock.arrow.circlepath",
                value: "\(viewModel.todayStats.snoozeCount)",
                label: "Snoozed",
                color: .orange
            )
            Spacer()
            statPill(
                icon: "percent",
                value: String(format: "%.0f%%", viewModel.todayStats.compliancePercentage),
                label: "Score",
                color: .blue
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func statPill(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.caption)
            Text(value)
                .font(.system(.body, design: .monospaced, weight: .medium))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Footer

    private var footerSection: some View {
        HStack {
            Button {
                openWindow(id: "stats")
            } label: {
                Label("Statistics", systemImage: "chart.bar.fill")
            }
            .buttonStyle(.borderless)

            Spacer()

            Button {
                openWindow(id: "settings")
            } label: {
                Label("Settings", systemImage: "gearshape.fill")
            }
            .buttonStyle(.borderless)

            Spacer()

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit", systemImage: "power")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
        }
        .font(.caption)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Helpers

    private var stateLabel: String {
        switch viewModel.timerState {
        case .idle: return "Ready to start"
        case .working: return "Next break in"
        case .warning: return "Break starting…"
        case .breaking: return "Rest your eyes"
        case .paused: return "Paused – Meeting Mode"
        case .snoozed: return "Snoozed"
        }
    }

    private var iconColor: Color {
        switch viewModel.timerState {
        case .warning, .breaking: return .orange
        case .paused: return .secondary
        default: return .accentColor
        }
    }
}
