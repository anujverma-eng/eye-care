// TimerState.swift
// EyeGuardian – Domain/Models

/// Represents all possible states of the work/break timer engine.
/// Marked `nonisolated` so it can be freely used across actor boundaries.
nonisolated enum TimerState: Sendable, Equatable {
    case idle
    case working
    case warning
    case breaking
    case paused
    case snoozed
}
