---
trigger: always_on
---

## Swift 6 & SwiftUI Senior Engineering Standards

### 1. Concurrency & Memory Safety

* **Swift 6 Strict Concurrency:** Adhere to strict concurrency checking. Use `Task` and `await` instead of completion handlers or `DispatchQueue`.
* **Global Actors:** Mark all UI-related classes (ViewModels and Views) with `@MainActor` to guarantee thread safety.
* **Actors for Services:** Use `actor` for background services like the `TimerEngine` or `StatsRepository` to prevent data races.
* **Zero Force Unwrapping:** Never use `!`. Always use `if let`, `guard let`, or provide a default value with `??`.

### 2. Modern State Management

* **The @Observable Macro:** Use the `@Observable` macro for all ViewModels. **Do not** use the deprecated `ObservableObject`, `@Published`, or `@ObservedObject`.
* **State Hoisting:** Keep `@State` local to the view. If the state is shared or complex, move it into a dedicated ViewModel.
* **Immutable Data:** Use `let` by default. Only use `var` when the value must change.

### 3. Architecture (MVVM-S)

* **Strict MVVM-S:** Separate code into **Models** (Data), **Views** (UI), **ViewModels** (UI State), and **Services** (Logic).
* **Service Injection:** Logic like "Meeting Detection" or "Timer Logic" must live in a **Service** class, not inside a ViewModel or View.
* **Dependency Inversion:** Use protocols for Services to allow for easy testing and future platform porting.

### 4. SwiftUI View Construction

* **View Decomposition:** No `body` property should exceed 30 lines. Break complex UI into smaller `private var` sub-views or separate `struct` components.
* **Performance:** Use `constant` bindings where possible. Avoid expensive calculations inside the `body` property; move them to the ViewModel.
* **Native Styling:** Use system materials (e.g., `.ultraThinMaterial`) and semantic colors (e.g., `.secondary`) to ensure the app looks native in both Light and Dark mode.

### 5. macOS System & AppKit Integration

* **NSWindow Leveling:** When implementing the "Blackout" screen, use `NSWindow` via `NSViewRepresentable`. Explicitly set the level to `NSWindow.Level.screenSaver`.
* **Energy Efficiency:** Use `ProcessInfo.processInfo.beginActivity` to ensure the system doesn't throttle the timer when the app is in the background.
* **Permissions Handling:** Implement a robust `PermissionsManager` that checks for `AXIsProcessTrusted()` (Accessibility) before attempting to show overlays.

### 6. Clean Code & Documentation

* **Self-Documenting Code:** Follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/).
* **Organization:** Use `// MARK: - [Section]` to organize properties, initialization, and methods.
* **Error Handling:** Use a custom `Error` enum for the app (e.g., `GuardianError`) and handle errors gracefully with user-facing alerts.