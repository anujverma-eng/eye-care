// DesignTokens.swift
// EyeGuardian — Design System Constants

import SwiftUI

// MARK: - Colors

enum EGColor {
    static let background = Color(red: 0.11, green: 0.11, blue: 0.118)   // #1C1C1E
    static let surface = Color(red: 0.173, green: 0.173, blue: 0.18)      // #2C2C2E
    static let accent = Color.blue                                          // system blue #0A84FF
    static let proAccent = Color.orange                                     // system orange #FF9F0A
    static let textPrimary = Color.white
    static let textSecondary = Color.secondary                              // #8E8E93
    static let destructive = Color(red: 1.0, green: 0.271, blue: 0.227)   // #FF453A

    static let complianceGreen = Color.green
    static let complianceAmber = Color.orange
    static let complianceRed = Color.red

    /// Returns the appropriate compliance color based on percentage (0–100).
    static func complianceColor(for percentage: Double) -> Color {
        if percentage >= 80 { return complianceGreen }
        if percentage >= 60 { return complianceAmber }
        return complianceRed
    }

    /// Timer ring color for each state.
    static func ringColor(for state: TimerPhase) -> Color {
        switch state {
        case .working:  return accent
        case .warning:  return complianceAmber
        case .breaking: return destructive
        case .idle:     return Color.gray
        }
    }
}

// MARK: - Spacing

enum EGSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

// MARK: - Fonts

enum EGFont {
    static let title = Font.title2.bold()
    static let body = Font.body
    static let caption = Font.caption
    static let timerCountdown = Font.system(.title, design: .monospaced).monospacedDigit()
    static let menuBarTimer = Font.system(.caption, design: .monospaced).monospacedDigit()
}

// MARK: - Layout

enum EGLayout {
    static let popoverWidth: CGFloat = 320
    static let popoverCornerRadius: CGFloat = 16
    static let ringSize: CGFloat = 120
    static let overlayFadeDuration: Double = 0.3
}
