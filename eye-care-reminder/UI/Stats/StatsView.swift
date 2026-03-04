// StatsView.swift
// EyeGuardian — Statistics Window

import SwiftUI
import SwiftData
import Charts
import UniformTypeIdentifiers

// MARK: - StatsView

/// Full statistics window: today-only for free, full history + insights for Pro.
struct StatsView: View {

    // MARK: - Properties

    @State var viewModel: StatsViewModel
    @State private var selectedPeriod: StatsPeriod = .week
    @State private var showPaywall = false

    init(modelContainer: ModelContainer) {
        self._viewModel = State(initialValue: StatsViewModel(modelContainer: modelContainer))
    }

    // MARK: - Internal Init (for previews / injection)

    init(viewModel: StatsViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body

    var body: some View {
        TabView {
            overviewTab
                .tabItem { Label("Overview", systemImage: "chart.pie.fill") }

            if EntitlementManager.shared.canUseAdvancedStats {
                historyTab
                    .tabItem { Label("History", systemImage: "chart.bar.fill") }

                insightsTab
                    .tabItem { Label("Insights", systemImage: "lightbulb.fill") }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
        .onAppear {
            viewModel.loadTodayStats()
            viewModel.loadHistoryStats()
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    // MARK: - Overview Tab (FREE)

    private var overviewTab: some View {
        VStack(spacing: EGSpacing.lg) {
            Text("Today's Stats")
                .font(EGFont.title)
                .foregroundStyle(EGColor.textPrimary)

            // Compliance Ring
            RingTimerView(
                progress: viewModel.todayCompliance / 100,
                color: EGColor.complianceColor(for: viewModel.todayCompliance),
                size: 100,
                label: "\(Int(viewModel.todayCompliance))%"
            )

            // Number Cards
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: EGSpacing.md) {
                statCard("Completed", "\(viewModel.todayCompleted)", .green)
                statCard("Snoozed", "\(viewModel.todaySnoozed)", .orange)
                statCard("Skipped", "\(viewModel.todaySkipped)", .red)
                statCard("Blinks", "\(viewModel.todayBlinkReminders)", .blue)
            }

            if !EntitlementManager.shared.canUseAdvancedStats {
                Divider()
                Button("Unlock full history with Pro") {
                    showPaywall = true
                }
                .buttonStyle(.borderedProminent)
                .tint(EGColor.proAccent)
            }

            Spacer()
        }
        .padding(EGSpacing.lg)
    }

    // MARK: - History Tab (PRO)

    private var historyTab: some View {
        VStack(spacing: EGSpacing.md) {
            Picker("Period", selection: $selectedPeriod) {
                ForEach(StatsPeriod.allCases, id: \.self) { period in
                    Text(period.displayName).tag(period)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .onChange(of: selectedPeriod) { _, newValue in
                viewModel.loadHistoryStats(days: newValue.days)
            }

            if !viewModel.dailyCompliance.isEmpty {
                // Bar Chart
                Chart(viewModel.dailyCompliance, id: \.date) { entry in
                    BarMark(
                        x: .value("Date", entry.date, unit: .day),
                        y: .value("Compliance", entry.percentage)
                    )
                    .foregroundStyle(EGColor.complianceColor(for: entry.percentage))
                }
                .chartYScale(domain: 0...100)
                .chartYAxisLabel("Compliance %")
                .frame(height: 200)
                .padding()
            } else {
                Text("No data yet")
                    .foregroundStyle(EGColor.textSecondary)
            }

            // Summary
            HStack(spacing: EGSpacing.lg) {
                statCard("Avg/Day", String(format: "%.1f", viewModel.averageBreaksPerDay), .blue)
                statCard("Snoozed", "\(viewModel.totalSnoozed)", .orange)
                statCard("Best Streak", "🔥 \(viewModel.bestStreak)d", .green)
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding(EGSpacing.md)
    }

    // MARK: - Insights Tab (PRO)

    private var insightsTab: some View {
        VStack(spacing: EGSpacing.lg) {
            Text("Insights")
                .font(EGFont.title)
                .foregroundStyle(EGColor.textPrimary)

            VStack(alignment: .leading, spacing: EGSpacing.md) {
                if let best = viewModel.bestDay {
                    insightRow(
                        "Your best day",
                        "\(Int(best.percentage))% compliance",
                        icon: "star.fill",
                        color: .green
                    )
                }

                if let hour = viewModel.worstHour {
                    insightRow(
                        "Most snoozes at",
                        "\(hour):00",
                        icon: "clock.fill",
                        color: .orange
                    )
                }

                insightRow(
                    "Blink reminders today",
                    "\(viewModel.todayBlinkReminders)",
                    icon: "eye.fill",
                    color: .blue
                )
            }
            .padding()

            Spacer()

            Button("Export CSV") {
                let csv = viewModel.exportCSV()
                let panel = NSSavePanel()
                panel.allowedContentTypes = [.commaSeparatedText]
                panel.nameFieldStringValue = "eyeguardian_stats.csv"
                if panel.runModal() == .OK, let url = panel.url {
                    try? csv.write(to: url, atomically: true, encoding: .utf8)
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(EGSpacing.lg)
    }

    // MARK: - Components

    private func statCard(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: EGSpacing.xs) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(EGSpacing.md)
        .background(EGColor.surface, in: RoundedRectangle(cornerRadius: 10))
    }

    private func insightRow(_ title: String, _ value: String, icon: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(title)
                .foregroundStyle(EGColor.textSecondary)
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundStyle(EGColor.textPrimary)
        }
    }
}

// MARK: - StatsPeriod

enum StatsPeriod: String, CaseIterable {
    case week, month, quarter

    var displayName: String {
        switch self {
        case .week:    return "7 Days"
        case .month:   return "30 Days"
        case .quarter: return "90 Days"
        }
    }

    var days: Int {
        switch self {
        case .week:    return 7
        case .month:   return 30
        case .quarter: return 90
        }
    }
}
