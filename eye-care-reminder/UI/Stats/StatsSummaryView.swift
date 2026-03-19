// StatsSummaryView.swift
// EyeGuardian — Mini Stats Summary for Menu Bar Popover

import SwiftUI

// MARK: - StatsSummaryView

/// Small inline stats summary shown in the popover.
struct StatsSummaryView: View {

    let breaksCompleted: Int
    let breaksSnoozed: Int

    var body: some View {
        HStack {
            Text("🔥 \(breaksCompleted) breaks taken · \(breaksSnoozed) snoozed")
                .font(.caption)
                .foregroundStyle(EGColor.textSecondary)
            Spacer()
        }
    }
}
