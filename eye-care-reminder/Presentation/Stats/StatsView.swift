// StatsView.swift
// EyeGuardian – Presentation/Stats

import SwiftUI
import Charts

// MARK: - StatsView

/// Compliance statistics dashboard showing today's stats and a 7-day chart.
/// Includes both break and blink compliance tracking.
struct StatsView: View {

    @Bindable var viewModel: MenuBarViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            ScrollView {
                VStack(spacing: 20) {
                    todayCard
                    blinkCard
                    weeklyChart
                }
                .padding()
            }
        }
        .frame(width: 440, height: 540)
        .task {
            await viewModel.refreshStats()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Statistics")
                .font(.headline)
            Spacer()
            Button("Done") { dismiss() }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
        }
        .padding()
    }

    // MARK: - Today Card

    private var todayCard: some View {
        GroupBox("Break Compliance") {
            HStack(spacing: 20) {
                todayStat(
                    icon: "checkmark.circle.fill",
                    value: "\(viewModel.todayStats.breaksTaken)",
                    label: "Breaks",
                    color: .green
                )

                Divider().frame(height: 40)

                todayStat(
                    icon: "clock.arrow.circlepath",
                    value: "\(viewModel.todayStats.snoozeCount)",
                    label: "Snoozed",
                    color: .orange
                )

                Divider().frame(height: 40)

                todayStat(
                    icon: "xmark.circle.fill",
                    value: "\(viewModel.todayStats.skippedCount)",
                    label: "Skipped",
                    color: .red
                )

                Divider().frame(height: 40)

                todayStat(
                    icon: "percent",
                    value: String(format: "%.0f%%", viewModel.todayStats.compliancePercentage),
                    label: "Score",
                    color: .blue
                )
            }
            .padding(.vertical, 8)
        }
    }

    // MARK: - Blink Card

    private var blinkCard: some View {
        GroupBox("Blink Reminders") {
            HStack(spacing: 20) {
                todayStat(
                    icon: "eye.fill",
                    value: "\(viewModel.todayStats.blinksShown)",
                    label: "Today",
                    color: .cyan
                )

                Divider().frame(height: 40)

                todayStat(
                    icon: "chart.line.uptrend.xyaxis",
                    value: weeklyBlinkTotal,
                    label: "This Week",
                    color: .teal
                )

                Divider().frame(height: 40)

                todayStat(
                    icon: "clock.fill",
                    value: blinkIntervalLabel,
                    label: "Interval",
                    color: .indigo
                )
            }
            .padding(.vertical, 8)
        }
    }

    // MARK: - Stat Cell

    private func todayStat(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(value)
                .font(.system(.title3, design: .monospaced, weight: .semibold))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Weekly Chart

    private var weeklyChart: some View {
        GroupBox("This Week") {
            if viewModel.weeklyStats.isEmpty {
                Text("No data yet – start taking breaks!")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(viewModel.weeklyStats, id: \.date) { day in
                    BarMark(
                        x: .value("Day", day.date, unit: .day),
                        y: .value("Breaks", day.breaksTaken)
                    )
                    .foregroundStyle(.green.gradient)
                    .cornerRadius(4)

                    BarMark(
                        x: .value("Day", day.date, unit: .day),
                        y: .value("Snoozed", day.snoozeCount)
                    )
                    .foregroundStyle(.orange.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
                .chartYAxisLabel("Events")
                .chartLegend(position: .bottom)
                .frame(height: 180)
                .padding(.vertical, 8)
            }
        }
    }

    // MARK: - Helpers

    private var weeklyBlinkTotal: String {
        let total = viewModel.weeklyStats.reduce(0) { $0 + $1.blinksShown }
        return "\(total)"
    }

    private var blinkIntervalLabel: String {
        "\(viewModel.settings.blinkInterval / 60)m"
    }
}
