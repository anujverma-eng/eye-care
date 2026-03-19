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
        ScrollView {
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
        }
        .frame(width: 420, height: 580)
        .background(EGColor.background)
        .preferredColorScheme(.dark)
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
            if EntitlementManager.shared.isPremium {
                // Already purchased
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("You are a Pro user!")
                        .font(.headline)
                        .foregroundStyle(.green)
                }
                .padding(.vertical, EGSpacing.md)
            } else if let product = EntitlementManager.shared.proProduct {
                // Product loaded — show purchase button
                Button {
                    Task { await purchase() }
                } label: {
                    HStack {
                        if isPurchasing {
                            ProgressView()
                                .controlSize(.small)
                        }
                        Text("Unlock Pro — \(product.displayPrice)")
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, EGSpacing.md)
                    .background(EGColor.proAccent, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(isPurchasing)
            } else {
                // No StoreKit config / product not available
                VStack(spacing: EGSpacing.sm) {
                    Text("Pro is available as an in-app purchase")
                        .font(.body)
                        .foregroundStyle(EGColor.textSecondary)
                        .multilineTextAlignment(.center)

                    Text("⚠️ Product not found — make sure you have a StoreKit configuration file in Xcode for testing.")
                        .font(.caption)
                        .foregroundStyle(EGColor.complianceAmber)
                        .multilineTextAlignment(.center)
                        .padding(EGSpacing.sm)
                        .background(EGColor.surface, in: RoundedRectangle(cornerRadius: 8))

                    // Dev mode: unlock for testing
                    Button("🔓 Unlock Pro (Dev Mode)") {
                        EntitlementManager.shared.devModeUnlock()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .controlSize(.regular)
                }
            }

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
