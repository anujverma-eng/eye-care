// StatsRepository.swift
// EyeGuardian – Data

import Foundation
import SwiftData

// MARK: - DailyStats

/// Aggregated statistics for a single day.
struct DailyStats: Sendable {
    let date: Date
    let breaksTaken: Int
    let snoozeCount: Int
    let skippedCount: Int
    let blinksShown: Int

    var totalEvents: Int { breaksTaken + snoozeCount + skippedCount }

    var compliancePercentage: Double {
        guard totalEvents > 0 else { return 100.0 }
        return (Double(breaksTaken) / Double(totalEvents)) * 100.0
    }
}

// MARK: - StatsRepository

/// Actor that manages CRUD operations for `BreakRecord` and `BlinkRecord` via SwiftData.
actor StatsRepository {

    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    // MARK: - Record Breaks

    func recordBreak(type: BreakType, snoozeDuration: Int? = nil) throws {
        let context = ModelContext(modelContainer)
        let record = BreakRecord(date: .now, type: type, snoozeDuration: snoozeDuration)
        context.insert(record)
        try context.save()
    }

    // MARK: - Record Blinks

    func recordBlink() throws {
        let context = ModelContext(modelContainer)
        let record = BlinkRecord(date: .now)
        context.insert(record)
        try context.save()
    }

    // MARK: - Fetch Stats

    func todayStats() throws -> DailyStats {
        let context = ModelContext(modelContainer)
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? .now

        let breakDescriptor = FetchDescriptor<BreakRecord>(
            predicate: #Predicate<BreakRecord> { record in
                record.date >= startOfDay && record.date < endOfDay
            }
        )

        let blinkDescriptor = FetchDescriptor<BlinkRecord>(
            predicate: #Predicate<BlinkRecord> { record in
                record.date >= startOfDay && record.date < endOfDay
            }
        )

        let breakRecords = try context.fetch(breakDescriptor)
        let blinkRecords = try context.fetch(blinkDescriptor)
        return aggregateStats(from: breakRecords, blinks: blinkRecords.count, date: startOfDay)
    }

    func weeklyStats() throws -> [DailyStats] {
        let context = ModelContext(modelContainer)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        guard let weekAgo = calendar.date(byAdding: .day, value: -6, to: today) else {
            return []
        }

        let breakDescriptor = FetchDescriptor<BreakRecord>(
            predicate: #Predicate<BreakRecord> { record in
                record.date >= weekAgo
            },
            sortBy: [SortDescriptor(\BreakRecord.date)]
        )

        let blinkDescriptor = FetchDescriptor<BlinkRecord>(
            predicate: #Predicate<BlinkRecord> { record in
                record.date >= weekAgo
            },
            sortBy: [SortDescriptor(\BlinkRecord.date)]
        )

        let breakRecords = try context.fetch(breakDescriptor)
        let blinkRecords = try context.fetch(blinkDescriptor)

        // Group by day
        var statsByDay: [DailyStats] = []
        for dayOffset in 0...6 {
            guard let dayStart = calendar.date(byAdding: .day, value: dayOffset, to: weekAgo) else { continue }
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart

            let dayBreaks = breakRecords.filter { $0.date >= dayStart && $0.date < dayEnd }
            let dayBlinks = blinkRecords.filter { $0.date >= dayStart && $0.date < dayEnd }
            statsByDay.append(aggregateStats(from: dayBreaks, blinks: dayBlinks.count, date: dayStart))
        }

        return statsByDay
    }

    // MARK: - Helpers

    private func aggregateStats(from records: [BreakRecord], blinks: Int, date: Date) -> DailyStats {
        let completed = records.filter { $0.breakType == .completed }.count
        let snoozed = records.filter { $0.breakType == .snoozed }.count
        let skipped = records.filter { $0.breakType == .skipped }.count

        return DailyStats(
            date: date,
            breaksTaken: completed,
            snoozeCount: snoozed,
            skippedCount: skipped,
            blinksShown: blinks
        )
    }
}
