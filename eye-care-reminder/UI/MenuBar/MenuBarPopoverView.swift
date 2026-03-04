// MenuBarPopoverView.swift
// EyeGuardian — Main Menu Bar Popover Panel

import SwiftUI

// MARK: - MenuBarPopoverView

/// Dark frosted glass popover displayed when clicking the menu bar icon.
struct MenuBarPopoverView: View {

    // MARK: - Properties

    @Bindable var viewModel: MenuBarViewModel
    @Environment(\.openWindow) private var openWindow

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            headerRow
            Divider().opacity(0.3)
            timerSection
            complianceRow
            Divider().opacity(0.3)
            quickActionsRow
            Divider().opacity(0.3)
            statsRow
            Divider().opacity(0.3)
            footerRow
        }
        .padding(EGSpacing.md)
        .frame(width: EGLayout.popoverWidth)
        .background(EGColor.background)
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
        .padding(.bottom, EGSpacing.md)
    }

    // MARK: - Timer Ring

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
                HStack(spacing: EGSpacing.xs) {
                    Circle()
                        .fill(EGColor.complianceAmber)
                        .frame(width: 8, height: 8)
                    Text("Meeting Mode")
                        .font(.caption)
                        .foregroundStyle(EGColor.complianceAmber)
                }
            }
        }
        .padding(.vertical, EGSpacing.md)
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
                    viewModel.resumeTimer()
                } else {
                    viewModel.pauseTimer()
                }
            } label: {
                Image(systemName: viewModel.currentPhase == .idle ? "play.fill" : "pause.fill")
                    .font(.title2)
                    .foregroundStyle(EGColor.textPrimary)
            }
            .buttonStyle(.plain)
            .help(viewModel.currentPhase == .idle ? "Resume" : "Pause")

            // Meeting Mode
            Button {
                viewModel.toggleMeetingMode()
            } label: {
                Image(systemName: viewModel.isMeetingMode ? "person.fill.checkmark" : "person.fill.badge.minus")
                    .font(.title2)
                    .foregroundStyle(
                        viewModel.isMeetingMode ? EGColor.complianceAmber : EGColor.textPrimary
                    )
            }
            .buttonStyle(.plain)
            .help("Meeting Mode")

            // Skip
            Button {
                if viewModel.currentPhase == .breaking {
                    viewModel.skipBreak()
                } else {
                    viewModel.skipToBreak()
                }
            } label: {
                Image(systemName: "forward.fill")
                    .font(.title2)
                    .foregroundStyle(EGColor.textPrimary)
            }
            .buttonStyle(.plain)
            .help(viewModel.currentPhase == .breaking ? "Skip Break" : "Skip to Break")
        }
        .padding(.vertical, EGSpacing.md)
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        Button {
            openWindow(id: "stats")
        } label: {
            HStack {
                Text("🔥 \(viewModel.todayBreaksCompleted) breaks taken · \(viewModel.todayBreaksSnoozed) snoozed")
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
            Button("Open Stats") {
                openWindow(id: "stats")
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
