// ProBadgeView.swift
// EyeGuardian — Inline Pro Lock Badge

import SwiftUI

// MARK: - ProBadgeView

/// Small orange "PRO" pill badge with lock icon.
/// Tapping presents the PaywallView as a sheet.
struct ProBadgeView: View {

    @State private var showPaywall = false

    var body: some View {
        Button {
            showPaywall = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                Text("PRO")
                    .font(.caption2.bold())
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(EGColor.proAccent, in: Capsule())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}
