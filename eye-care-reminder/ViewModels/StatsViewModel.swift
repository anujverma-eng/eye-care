// StatsViewModel.swift
// EyeGuardian — Statistics ViewModel

import Foundation
import SwiftData

// MARK: - StatsViewModel

@MainActor @Observable
final class StatsViewModel {

    // MARK: - Today Stats

    private(set) var todayCompleted: Int = 0
    private(set) var todaySnoozed: Int = 0
    private(set) var todaySkipped: Int = 0
    private(set) var todayCompliance: Double = 0
    private(set) var todayBlinkReminders: Int = 0

    // MARK: - History (Pro)

    private(set) var dailyCompliance: [(date: Date, percentage: Double)] = []
    private(set) var bestStreak: Int = 0
    private(set) var averageBreaksPerDay: Double = 0
    private(set) var totalSnoozed: Int = 0
    private(set) var bestDay: (date: Date, percentage: Double)?
    private(set) var worstHour: Int?

    // MARK: - Dependencies

    private let modelContainer: ModelContainer

    // MARK: - Init

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    // MARK: - Load Today

    func loadTodayStats() {
        let context = ModelContext(modelContainer)
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? .now

        let predicate = #Predicate<BreakRecord> {
            $0.date >= start && $0.date < end
        }
        let descriptor = FetchDescriptor<BreakRecord>(predicate: predicate)

        do {
            let records = try context.fetch(descriptor)
            todayCompleted = records.filter { $0.type == "completed" }.count
            todaySnoozed = records.filter { $0.type == "snoozed" }.count
            todaySkipped = records.filter { $0.type == "skipped" }.count
            let total = records.count
            todayCompliance = total > 0 ? (Double(todayCompleted) / Double(total)) * 100 : 100
        } catch {
            print("[StatsViewModel] Error loading today stats: \(error.localizedDescription)")
        }

        // Blink
        let blinkPredicate = #Predicate<BlinkRecord> {
            $0.date >= start && $0.date < end
        }
        let blinkDescriptor = FetchDescriptor<BlinkRecord>(predicate: blinkPredicate)
        do {
            todayBlinkReminders = try context.fetch(blinkDescriptor).count
        } catch {
            print("[StatsViewModel] Error loading blink stats: \(error.localizedDescription)")
        }
    }

    // MARK: - Load History (Pro)

    func loadHistoryStats(days: Int = 30) {
        guard EntitlementManager.shared.canUseAdvancedStats else { return }

        let context = ModelContext(modelContainer)
        let calendar = Calendar.current
        let end = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: .now) ?? .now)
        let start = calendar.date(byAdding: .day, value: -days, to: end) ?? end

        let predicate = #Predicate<BreakRecord> {
            $0.date >= start && $0.date < end
        }
        let descriptor = FetchDescriptor<BreakRecord>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date)]
        )

        do {
            let records = try context.fetch(descriptor)

            // Group by day
            var byDay: [Date: [BreakRecord]] = [:]
            for record in records {
                let day = calendar.startOfDay(for: record.date)
                byDay[day, default: []].append(record)
            }

            // Daily compliance
            dailyCompliance = byDay.map { (day, dayRecords) in
                let completed = dayRecords.filter { $0.type == "completed" }.count
                let total = dayRecords.count
                let pct = total > 0 ? (Double(completed) / Double(total)) * 100 : 0
                return (date: day, percentage: pct)
            }.sorted { $0.date < $1.date }

            // Average breaks per day
            let totalCompleted = records.filter { $0.type == "completed" }.count
            let activeDays = max(1, byDay.count)
            averageBreaksPerDay = Double(totalCompleted) / Double(activeDays)

            // Total snoozed
            totalSnoozed = records.filter { $0.type == "snoozed" }.count

            // Best day
            bestDay = dailyCompliance.max(by: { $0.percentage < $1.percentage })

            // Best streak (consecutive days with ≥80% compliance)
            bestStreak = calculateStreak(dailyCompliance)

            // Worst hour (hour with most snoozes)
            let snoozedRecords = records.filter { $0.type == "snoozed" }
            let hourCounts = Dictionary(grouping: snoozedRecords) { calendar.component(.hour, from: $0.date) }
            worstHour = hourCounts.max(by: { $0.value.count < $1.value.count })?.key

        } catch {
            print("[StatsViewModel] Error loading history: \(error.localizedDescription)")
        }
    }

    // MARK: - CSV Export

    func exportCSV() -> String {
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<BreakRecord>(sortBy: [SortDescriptor(\.date)])

        guard let records = try? context.fetch(descriptor) else { return "" }

        var csv = "Date,Type,Snooze Duration (min),Work Interval (min)\n"
        let formatter = ISO8601DateFormatter()

        for record in records {
            let date = formatter.string(from: record.date)
            let snooze = record.snoozeDuration.map(String.init) ?? ""
            csv += "\(date),\(record.type),\(snooze),\(record.workIntervalUsed)\n"
        }

        return csv
    }

    // MARK: - Streak Calculation

    private func calculateStreak(_ data: [(date: Date, percentage: Double)]) -> Int {
        var maxStreak = 0
        var currentStreak = 0

        for entry in data {
            if entry.percentage >= 80 {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }

        return maxStreak
    }
}
