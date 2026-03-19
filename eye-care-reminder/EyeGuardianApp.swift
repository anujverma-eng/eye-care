// EyeGuardianApp.swift
// EyeGuardian — App Entry Point

import SwiftUI
import SwiftData

// MARK: - EyeGuardianApp

/// Menu bar–only macOS app that enforces the 20-20-20-20 rule.
/// Uses `MenuBarExtra` as the primary UI and SwiftData for stats persistence.
@main
struct EyeGuardianApp: App {

    // MARK: - State

    @State private var viewModel: MenuBarViewModel
    @State private var settings: AppSettings
    @State private var showOnboarding: Bool

    // MARK: - SwiftData

    private let modelContainer: ModelContainer

    // MARK: - Init

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainer(
                for: BreakRecord.self,
                     BlinkRecord.self,
                     ExerciseRecord.self,
                     CustomReminder.self
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        self.modelContainer = container

        let appSettings = AppSettings()
        self._settings = State(initialValue: appSettings)
        self._viewModel = State(initialValue: MenuBarViewModel(
            settings: appSettings,
            modelContainer: container
        ))
        // Show onboarding if not completed
        self._showOnboarding = State(initialValue: !appSettings.hasCompletedOnboarding)
    }

    // MARK: - Scene

    var body: some Scene {
        // Menu Bar Extra — primary interface
        MenuBarExtra {
            MenuBarPopoverView(viewModel: viewModel)
                .modelContainer(modelContainer)
                .frame(width: EGLayout.popoverWidth)
                .preferredColorScheme(.dark)
                .onAppear {
                    // Auto-start the timer on app launch (if already onboarded)
                    if settings.hasCompletedOnboarding && viewModel.currentPhase == .idle {
                        viewModel.startTimer()
                    }
                }
        } label: {
            menuBarLabel
        }
        .menuBarExtraStyle(.window)

        // Settings Window
        Window("EyeGuardian Settings", id: "settings") {
            SettingsView(
                settings: settings,
                soundManager: viewModel.soundManager,
                onApply: { [viewModel] in
                    viewModel.applySettingsAndRestart()
                }
            )
            .modelContainer(modelContainer)
            .preferredColorScheme(.dark)
        }
        .windowStyle(.titleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)

        // Stats Window
        Window("EyeGuardian Statistics", id: "stats") {
            StatsView(viewModel: StatsViewModel(modelContainer: modelContainer))
                .modelContainer(modelContainer)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.titleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)
    }

    // MARK: - Menu Bar Label

    @ViewBuilder
    private var menuBarLabel: some View {
        HStack(spacing: 4) {
            Image(systemName: viewModel.menuBarIcon)
                .symbolRenderingMode(.monochrome)
            if viewModel.currentPhase != .idle {
                Text(viewModel.formattedTime)
                    .font(EGFont.menuBarTimer)
            }
        }
    }
}
