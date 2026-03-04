// PaywallView.swift
// EyeGuardian — Pro Upgrade Sheet

import SwiftUI
import StoreKit

// MARK: - PaywallView

/// Modal sheet presenting EyeGuardian Pro features and purchase option.
struct PaywallView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: EGSpacing.lg) {
            // Close button
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(EGColor.textSecondary)
                }
                .buttonStyle(.plain)
            }

            proBadgeAnimation
            titleSection
            featuresList
            purchaseButton
            footerLinks
        }
        .padding(EGSpacing.xl)
        .frame(width: 400, height: 540)
        .background(EGColor.background)
    }

    // MARK: - Pro Badge

    private var proBadgeAnimation: some View {
        Image(systemName: "star.fill")
            .font(.system(size: 56))
            .foregroundStyle(EGColor.proAccent)
            .symbolEffect(.pulse)
    }

    // MARK: - Title

    private var titleSection: some View {
        VStack(spacing: EGSpacing.xs) {
            Text("EyeGuardian Pro")
                .font(.title.bold())
                .foregroundStyle(EGColor.textPrimary)

            Text("Everything you need for total eye health")
                .font(.body)
                .foregroundStyle(EGColor.textSecondary)
        }
    }

    // MARK: - Features

    private var featuresList: some View {
        VStack(alignment: .leading, spacing: EGSpacing.md) {
            featureRow("magnifyingglass", "Smart Meeting Detection", "Auto-pause during calls")
            featureRow("eye.fill", "Eye Exercise Sessions", "Guided exercises every 2 hours")
            featureRow("chart.bar.fill", "Full Stats History & Charts", "Track your progress over time")
            featureRow("heart.fill", "Apple Health Sync", "Log breaks as mindful sessions")
            featureRow("bell.fill", "Custom Reminders", "Drink water, stretch, and more")
            featureRow("calendar", "Schedule Mode", "Active hours only")
        }
        .padding(EGSpacing.md)
        .background(EGColor.surface, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Purchase Button

    private var purchaseButton: some View {
        VStack(spacing: EGSpacing.sm) {
            Button {
                Task { await purchase() }
            } label: {
                HStack {
                    if isPurchasing {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Text(purchaseLabel)
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, EGSpacing.md)
                .background(EGColor.proAccent, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing)

            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(EGColor.destructive)
            }

            Button("Restore Purchase") {
                Task {
                    await EntitlementManager.shared.restore()
                    if EntitlementManager.shared.isPremium {
                        dismiss()
                    }
                }
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(EGColor.accent)
        }
    }

    // MARK: - Footer

    private var footerLinks: some View {
        HStack(spacing: EGSpacing.lg) {
            Link("Privacy Policy", destination: URL(string: "https://eyeguardian.app/privacy")!)
            Link("Terms", destination: URL(string: "https://eyeguardian.app/terms")!)
        }
        .font(.caption2)
        .foregroundStyle(EGColor.textSecondary.opacity(0.6))
    }

    // MARK: - Helpers

    private var purchaseLabel: String {
        if let product = EntitlementManager.shared.proProduct {
            return "Unlock Pro — \(product.displayPrice)"
        }
        return "Unlock Pro"
    }

    private func purchase() async {
        isPurchasing = true
        errorMessage = nil
        do {
            try await EntitlementManager.shared.purchase()
            if EntitlementManager.shared.isPremium {
                dismiss()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isPurchasing = false
    }

    private func featureRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(spacing: EGSpacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(EGColor.proAccent)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.bold())
                    .foregroundStyle(EGColor.textPrimary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(EGColor.textSecondary)
            }
        }
    }
}
