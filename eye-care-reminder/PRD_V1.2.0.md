## 0. PROJECT IDENTITY

**App Name:** EyeGuardian
**Platform:** macOS 14 (Sonoma) minimum, built with Swift 5.10+ and SwiftUI
**Type:** Menu bar app (no Dock icon, no main window)
**Distribution:** Mac App Store + Direct `.dmg` (notarized)
**Pricing:** Freemium — Free core tier + EyeGuardian Pro (one-time purchase via StoreKit 2)
**Architecture:** MVVM — strict layer separation: Models, Services (actors/classes), ViewModels (@Observable @MainActor), Views (SwiftUI)
**Style:** Full rewrite from scratch. Do NOT reuse old files. Write clean, production-grade Swift 5.10 code with full concurrency correctness (Swift 6 compatible, no warnings).

---

## 1. DESIGN SYSTEM

### Visual Style
- **Inspiration:** DeskRest macOS app — clean, minimal, dark-first
- **Menu bar popover:** Dark frosted glass panel (`NSVisualEffectView` with `.hudWindow` material), rounded corners (16pt), no title bar
- **Color palette:**
  - Background: `#1C1C1E` (system dark) with vibrancy
  - Surface: `#2C2C2E`
  - Accent: `#0A84FF` (system blue) — used for active timer ring, CTAs
  - Pro accent: `#FF9F0A` (system orange) — Pro badge, locked feature icons
  - Text primary: `.white`
  - Text secondary: `.secondary` / `#8E8E93`
  - Destructive: `#FF453A`
- **Typography:** SF Pro — title `.title2 .bold`, body `.body`, caption `.caption .monospaced` for timer
- **Icons:** SF Symbols throughout — no custom icon assets except app icon and exercise GIFs
- **Transitions:** All overlays fade in/out (0.3s ease). All state transitions animated.
- **Break overlay:** Full-screen, covers all Spaces and all monitors (`NSWindow.Level.screenSaver`, `.canJoinAllSpaces`)

### Component Standards
- All SwiftUI views must use `@Observable` ViewModels (not `ObservableObject`)
- No `@StateObject` / `@ObservedObject` — use `@State` with `@Observable` classes
- All async work via `async/await` + structured concurrency — no callbacks, no Combine
- SwiftData for all persistent records (no raw CoreData, no JSON files)
- UserDefaults only for lightweight preferences (wrapped in `AppSettings`)

---

## 2. ARCHITECTURE

### Layer Map
```
EyeGuardianApp (entry, @main)
│
├── Domain/
│   ├── Models/              # Pure value types, enums, SwiftData @Model classes
│   │   ├── AppSettings.swift
│   │   ├── TimerState.swift
│   │   ├── BlinkReminderStyle.swift
│   │   ├── BreakRecord.swift       (@Model)
│   │   ├── BlinkRecord.swift       (@Model)
│   │   ├── ExerciseRecord.swift    (@Model) [PRO]
│   │   └── CustomReminder.swift    (@Model) [PRO]
│   │
│   └── Services/            # Business logic, actors, managers
│       ├── TimerEngine.swift          (actor)
│       ├── BlinkReminderEngine.swift  (@MainActor @Observable)
│       ├── OverlayManager.swift       (@MainActor @Observable)
│       ├── SoundManager.swift         (@MainActor)
│       ├── PermissionsManager.swift   (@MainActor @Observable)
│       ├── EntitlementManager.swift   (@MainActor @Observable, singleton)
│       ├── StoreKitManager.swift      (@MainActor @Observable) [PRO]
│       ├── MeetingDetector.swift      (@MainActor @Observable) [PRO]
│       ├── IdleDetector.swift         (@MainActor @Observable) [PRO]
│       ├── EyeExerciseEngine.swift    (@MainActor @Observable) [PRO]
│       └── HealthKitBridge.swift      (@MainActor) [PRO]
│
├── ViewModels/
│   ├── MenuBarViewModel.swift         (@MainActor @Observable) — central coordinator
│   ├── StatsViewModel.swift           (@MainActor @Observable)
│   └── OnboardingViewModel.swift      (@MainActor @Observable)
│
└── UI/
    ├── MenuBar/
    │   ├── MenuBarPopoverView.swift    — main popover panel
    │   └── MenuBarLabelView.swift      — icon + countdown in menu bar
    ├── Overlays/
    │   ├── WarningOverlayView.swift    — 5-sec pre-break warning
    │   ├── BlackoutOverlayView.swift   — enforced break screen
    │   ├── BlinkBannerView.swift
    │   ├── BlinkFlashView.swift
    │   ├── BlinkAnimatedEyeView.swift
    │   └── EyeExerciseOverlayView.swift [PRO]
    ├── Stats/
    │   ├── StatsView.swift             — full window
    │   └── StatsSummaryView.swift      — mini summary in popover
    ├── Settings/
    │   └── SettingsView.swift          — tabbed settings window
    ├── Onboarding/
    │   └── OnboardingView.swift        — multi-step wizard
    ├── Paywall/
    │   ├── PaywallView.swift           — Pro upgrade sheet
    │   └── ProBadgeView.swift          — inline lock icon component
    └── Shared/
        ├── RingTimerView.swift         — animated countdown ring (DeskRest style)
        └── DesignTokens.swift          — colors, fonts, spacing constants
```

---

## 3. FEATURE SPECIFICATIONS

---

### FREE TIER — ALL USERS

#### F1: Core 20-20-20 Timer Engine
- `TimerEngine` is a Swift `actor` — fully isolated, thread-safe
- State machine: `idle → working → warning → breaking → working` (loops)
- `ProcessInfo.beginActivity(.userInitiated, .idleSystemSleepDisabled)` to prevent throttling
- Handles sleep/wake: on `NSWorkspace.willSleepNotification` pause, on `NSWorkspace.didWakeNotification` resume
- Config: work interval (default 20 min, range 1–120 min), break duration (default 20 sec, range 5–300 sec), warning duration (default 5 sec, range 3–30 sec)
- Emits delegate callbacks to `MenuBarViewModel` via `TimerEngineDelegate` protocol

#### F2: Warning Overlay (5-second pre-break)
- Full-screen `NSWindow` at `.screenSaver` level on ALL connected screens
- SwiftUI content: dark semi-transparent overlay
- Large countdown ("Break in 3…") centered
- Snooze buttons: 1 min / 5 min / 10 min (all configurable in settings)
- Keyboard shortcut: `Space` = snooze default, `Esc` = snooze default
- Auto-advances to blackout if no action taken

#### F3: Blackout/Blur Break Overlay
- Same window setup as warning — covers all screens, all Spaces
- User setting: Full Blackout (pure `#000000` background) OR Blur (NSVisualEffectView `.fullScreenUI` material)
- Content displayed:
  - Large animated ring countdown (DeskRest-style `RingTimerView`) — white ring depleting over break duration
  - Instruction text: "Rest your eyes" (large) + "Look 20 feet away · Blink 20 times · Close your eyes" (secondary)
  - Seconds remaining counter below ring
- Smooth 0.3s fade-in, 0.3s fade-out when break ends
- Cannot be dismissed early (no close button, no click-through)
- Sound: plays `"Purr"` system sound on break start, `"Hero"` on break end (if `soundEnabled`)

#### F4: Manual Meeting Mode
- Toggle in menu bar popover — one tap pauses all timers (break + blink)
- Menu bar icon changes: normal eye SF Symbol → slashed eye symbol when active
- Visual indicator in popover: amber dot + "Meeting Mode" label
- Meeting mode persists across sessions (saved to `AppSettings`)
- Keyboard shortcut: user-configurable (default: none, set in Settings)

#### F5: Blink Reminder Engine
- Independent timer from `TimerEngine` — does NOT share state
- Default interval: every 2 minutes within a work cycle
- Resets when a main break occurs
- Pauses during Meeting Mode
- Three visual styles (user picks in settings):
  - **Banner:** small pill-shaped dark banner, top-center of screen, "👁 Blink!" text, fades in/out in 1 second
  - **Screen Flash:** full-screen white flash at 8% opacity for 1 second
  - **Animated Eye:** SF Symbol `eye.fill` scales up (1.0→1.5x) and back with a blink animation, shown center-screen for 1 second
- All blink overlays: `ignoresMouseEvents = true`, `NSWindow.Level.popUpMenu`, auto-dismiss after 1.1 seconds
- Optional audio: chime (`"Tink"`), beep (`"Pop"`), voice (`"Blow"`) — off by default
- Interval range: 1–10 minutes (slider in settings)

#### F6: Menu Bar Popover (FREE version)
Design: dark frosted glass panel, 320pt wide, rounded 16pt corners. Sections from top to bottom:

1. **Header row:** App icon (small) + "EyeGuardian" title + Settings gear icon (right-aligned)
2. **Timer Ring section:** `RingTimerView` — 120pt diameter animated ring showing time remaining in current state. Color: blue when working, amber when warning, red when breaking, gray when paused. Center text: `mm:ss` countdown in monospaced caption font. Below ring: state label ("Working" / "On Break" / "Paused" / "Meeting")
3. **Compliance row:** Today's compliance score as a horizontal progress bar. Label: "Today: 87% compliance". Color matches score (green ≥80%, amber 60–79%, red <60%).
4. **Quick actions row:** Three icon buttons horizontally — `pause.fill`/`play.fill` (pause/resume), `person.fill.badge.minus` (meeting mode toggle), `forward.fill` (skip break / skip to next)
5. **Stats mini row:** "🔥 4 breaks taken · 1 snoozed" — tappable, opens Stats window
6. **Footer:** "Open Stats" button (left) + "Quit" button (right, small, destructive color)

#### F7: Settings Window (FREE settings tabs)
Tabbed window, two tabs visible to free users:

**Tab 1 — Timer**
- Work interval slider (1–120 min) with text field
- Break duration slider (5–300 sec) with text field
- Warning duration slider (3–30 sec)
- Snooze options: three configurable time pickers (default 1/5/10 min)
- Overlay style toggle: Blackout vs Blur (with live mini preview)
- Sound toggle

**Tab 2 — Blink Reminders**
- Master enable toggle
- Interval slider (1–10 min)
- Visual style picker (Banner / Flash / Animated Eye) with live preview button
- Audio toggle + sound picker
- "Preview" button that fires a test blink reminder immediately

**Pro tab (locked, shows paywall):** visible but shows `ProBadgeView` overlay with "Upgrade to Pro" CTA

#### F8: Basic Stats (FREE — today only)
- Accessible from popover "Stats mini row" tap or "Open Stats" button
- Shows TODAY only:
  - Breaks completed count
  - Breaks snoozed count
  - Compliance % (completed / total triggered)
  - Blink reminders shown today
- Simple number cards UI, no charts
- "Unlock full history with Pro" CTA at bottom

#### F9: Onboarding Wizard
Multi-step animated wizard on first launch. Steps slide in with spring animation. Progress dots indicator at top.

**Step 1 — Welcome**
- Large eye SF Symbol animation (pulse)
- Title: "Protect Your Eyes, Build a Habit"
- Body: Brief explanation of 20-20-20-20 rule
- "Get Started →" button

**Step 2 — Accessibility Permission**
- Shield SF Symbol
- Title: "One Permission Needed"
- Body: "To show break reminders above ALL apps — including fullscreen — we need Accessibility access."
- "Open System Settings" button → opens `x-apple.systempreferences:...Accessibility`
- Live status indicator (polls every 2 sec): gray dot "Not granted" → green dot "✓ Granted"
- "Skip for now" link (small, secondary)

**Step 3 — Notifications (optional)**
- Bell SF Symbol
- Title: "Optional: Sound Alerts"
- "Enable Notifications" button + "Skip" link

**Step 4 — Configure Your Timer**
- Three sliders: Work interval, Break duration, Snooze default
- Live preview: "You'll take a break every X minutes for Y seconds"
- Preset buttons: "Default (20/20)", "Pomodoro (25/5)", "Custom"

**Step 5 — Ready**
- Animated checkmark
- Summary card: shows chosen settings
- "Start Protecting My Eyes 👁" CTA button → starts timer, closes onboarding, shows menu bar

---

### PRO TIER — `EntitlementManager.shared.isPremium == true`

All Pro features are **fully implemented** in code but gated behind `EntitlementManager`. When `isPremium` is false, Pro UI shows a lock icon (`ProBadgeView`) and tapping opens `PaywallView`.

#### P1: EntitlementManager (the gate for everything Pro)
```swift
@MainActor @Observable
final class EntitlementManager {
    static let shared = EntitlementManager()
    private(set) var isPremium: Bool = false
    
    var canUseSmartMeeting: Bool    { isPremium }
    var canUseEyeExercises: Bool    { isPremium }
    var canUseAppleHealth: Bool     { isPremium }
    var canUseAdvancedStats: Bool   { isPremium }
    var canUseCustomReminders: Bool { isPremium }
    var canUseIdleDetection: Bool   { isPremium }
    var canUseScheduleMode: Bool    { isPremium }
    
    // StoreKit 2 purchase, restore, transaction listener
    static let productID = "com.eyeguardian.pro"
}
```

#### P2: Smart Meeting Detection
`MeetingDetector` service, runs when `canUseSmartMeeting && settings.smartMeetingEnabled`.

Detection strategy (layered, in order of reliability):
1. **`NSWorkspace.shared.runningApplications`** — check for bundle IDs: `com.tinyspeck.slackmacgap`, `com.microsoft.teams2`, `us.zoom.xos`, `com.apple.facetime`, `com.google.Chrome`, `com.microsoft.teams`
2. **CoreAudio HAL mic-in-use check** (requires `com.apple.security.device.audio-input` entitlement) — detect if any audio input stream is actively running. This is the "call is live" signal.
3. **AXUIElement browser window title check** — if Chrome/Safari is frontmost, read window title via Accessibility API. Match against: "Meet", "Zoom", "Teams", "Webex", "whereby.com"

Combined logic: if (meeting app is running AND mic stream is active) → auto-pause timers.

Auto-resume: when mic stream becomes inactive AND meeting app moves to background → resume timers after 30-second grace period.

Settings toggle in Pro settings tab: "Auto-detect meetings" with sub-options for each app.

UI: when auto-detected, popover shows blue dot "Meeting detected — timers paused" instead of amber manual meeting mode indicator.

#### P3: Idle / Away Detection
`IdleDetector` service using `CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)`.

- Configurable idle threshold (default: 2 minutes, range: 1–15 min)
- When idle threshold exceeded: pause `TimerEngine` + `BlinkReminderEngine`
- On activity resume: restart timers from where they paused (don't reset)
- Polls every 30 seconds via `Task.sleep`
- Settings: enable/disable toggle + threshold slider in Pro tab

#### P4: Eye Exercise Engine & Overlay
`EyeExerciseEngine` triggers after configurable continuous work time (default: 120 min).

5 exercises, shown in sequence during a dedicated overlay:

| Exercise | Duration | Animation |
|---|---|---|
| Eyeball Rotations | 20 sec | GIF/Lottie: eye rotating in circle |
| Focus Shift (near→far) | 20 sec | GIF: eye zooming in/out |
| Palming | 30 sec | GIF: hands covering eyes |
| Rapid Blinking | 15 sec | GIF: rapid eye blink |
| Figure-8 Eye Movement | 20 sec | GIF: eye following figure-8 path |

`EyeExerciseOverlayView` design:
- Same full-screen dark overlay as break
- Exercise name as title (large)
- GIF/animated illustration centered (200x200pt) — use animated SF Symbols or bundled GIF assets
- Progress ring showing time remaining for current exercise
- Exercise counter: "Exercise 2 of 5"
- "Skip this exercise" button (small, secondary)
- "Skip all" button (destructive, small, bottom)
- Total session: ~105 seconds

Trigger: after `exerciseInterval` minutes of continuous work. Shows a 10-second warning overlay first ("Eye exercises in 10 seconds") with "Postpone 15 min" option.

Settings: enable/disable, interval slider (30–240 min), option to show exercises during regular breaks vs separate overlay.

#### P5: Advanced Stats Dashboard
`StatsView` with Pro content unlocked. Full window (600x500pt minimum).

Three tabs in Stats window:

**Tab 1 — Overview (today)**
- Large compliance ring (like Apple Watch rings) — breaks compliance in blue, blink compliance in green
- Number cards: breaks taken, snoozed, skipped, total screen time tracked today
- Blink reminders: shown vs expected ratio

**Tab 2 — History (7/30/90 days)**
- Bar chart (using Swift Charts): daily compliance % over selected period
- Line chart: snooze frequency trend
- "Best streak" callout card: "🔥 7-day streak"
- Summary stats: avg breaks/day, avg compliance %, total snoozed

**Tab 3 — Insights**
- "Your best day": highest compliance
- "Your worst time": hour of day with most snoozes
- "Blink compliance": % of reminders acknowledged
- Export CSV button: exports all records

All charts built with `Swift Charts` framework (native, macOS 14+).

#### P6: Apple Health Integration
`HealthKitBridge` service. Requires `com.apple.developer.healthkit` entitlement.

Writes three data types on each break completion:
1. **Mindful Session** (`HKCategoryTypeIdentifier.mindfulSession`) — duration = break duration
2. **Custom category** logged as metadata on mindful session: `"EyeGuardianBreak": true`
3. Eye exercise sessions logged separately as mindful sessions with metadata `"EyeGuardianExercise": true`

Permission request:
- Shown in onboarding Step 3 (optional, after notifications)
- Or triggered when user enables Health in Pro Settings tab
- Request only write permissions (no read needed)

Settings: toggle in Pro tab "Sync to Apple Health" — when enabled, every completed break and exercise session writes to Health automatically.

#### P7: Custom Reminders
Separate from the 20-20 break timer. User can create N custom reminders.

`CustomReminder` SwiftData model:
```swift
@Model final class CustomReminder {
    var title: String          // e.g. "Drink water"
    var message: String        // e.g. "Stay hydrated!"
    var intervalMinutes: Int   // any value 1–480
    var soundName: String      // any system sound name
    var overlayColor: String   // hex color string
    var isEnabled: Bool
    var lastFiredAt: Date?
}
```

UI: "Custom Reminders" section in Pro Settings tab. List of reminders with add/edit/delete. Each reminder fires a small banner overlay (same `BlinkBannerView` style but with custom color + custom message text).

#### P8: Schedule Mode (Work Hours Only)
User defines "active hours" — timers only run during this window.

- Start time picker + End time picker (default: 9:00 AM – 6:00 PM)
- Days of week selector (checkboxes: Mon–Sun)
- Outside schedule: timers auto-pause, menu bar icon shows moon symbol
- At schedule start: timers auto-resume, notification "EyeGuardian is active"

Settings: in Pro tab "Schedule" section.

#### P9: Paywall & Upgrade Flow
`PaywallView` — modal sheet, dark style matching app.

Layout:
- Top: animated Pro badge (orange star burst, subtle pulse animation)
- Title: "EyeGuardian Pro"
- Subtitle: "Everything you need for total eye health"
- Feature list (6 items with SF Symbol icons + descriptions):
  - 🔍 Smart Meeting Detection
  - 👁 Eye Exercise Sessions
  - 📊 Full Stats History & Charts
  - ❤️ Apple Health Sync
  - ⏰ Custom Reminders
  - 🗓 Schedule Mode
- Price: loaded from StoreKit product (e.g. "$4.99 one-time")
- CTA button: "Unlock Pro — $X.XX" (full width, orange accent)
- "Restore Purchase" link below button
- "Privacy Policy" + "Terms" links at bottom (small)

`ProBadgeView` — inline component used throughout settings:
- Small orange "PRO" pill badge
- When tapped: presents `PaywallView` as a sheet

---

## 4. MENU BAR POPOVER — PRO VERSION (additions)

When `isPremium`, popover gains:
- **Meeting status row:** when auto-detected meeting active — blue animated dot + "Meeting detected"
- **Exercise countdown row:** "Next eye exercises in 1h 45m" with progress bar
- **Streak badge:** "🔥 5 day streak" small badge in stats row

---

## 5. SETTINGS WINDOW — COMPLETE TAB STRUCTURE

```
Settings Window (500pt wide, height: content-sized)
│
├── Tab: Timer           (free)
├── Tab: Blink           (free)
├── Tab: Notifications   (free)
├── Tab: Pro ─────────── (shows ProBadgeView overlay if not premium)
│   ├── Smart Meeting Detection section
│   ├── Idle Detection section
│   ├── Eye Exercises section
│   ├── Schedule Mode section
│   ├── Custom Reminders section (list)
│   └── Apple Health section
└── Tab: About
    ├── Version info
    ├── "Rate on App Store" link
    ├── "Send Feedback" mailto link
    └── Restore Purchase button
```

---

## 6. DATA MODELS (SwiftData)

```swift
// BreakRecord — one per break event
@Model final class BreakRecord {
    var date: Date
    var type: String          // "completed" | "snoozed" | "skipped"
    var snoozeDuration: Int?
    var workIntervalUsed: Int // what setting was active
}

// BlinkRecord — one per blink reminder shown
@Model final class BlinkRecord {
    var date: Date
    var acknowledged: Bool    // was it visible when shown (not during meeting)
}

// ExerciseRecord — one per completed eye exercise session [PRO]
@Model final class ExerciseRecord {
    var date: Date
    var exercisesCompleted: Int  // 0–5
    var skipped: Bool
}

// CustomReminder — user-created reminders [PRO]
@Model final class CustomReminder {
    var title: String
    var message: String
    var intervalMinutes: Int
    var soundName: String
    var overlayColor: String
    var isEnabled: Bool
    var lastFiredAt: Date?
}
```

SwiftData `ModelContainer` initialized in `EyeGuardianApp.init()` with all four models.

---

## 7. SHARED COMPONENTS TO BUILD FIRST

Before building any feature views, build these reusable components:

**`RingTimerView`** — the core visual element used everywhere:
```
Parameters: progress (0.0–1.0), color: Color, size: CGFloat, label: String
Renders: circular progress ring (stroke, rounded lineCap)
Center: label text (mm:ss or percentage)
Animation: smooth linear progress update every second
```

**`DesignTokens.swift`** — all colors, fonts, spacing as static constants:
```swift
enum EGColor {
    static let background = Color(hex: "#1C1C1E")
    static let surface = Color(hex: "#2C2C2E")
    static let accent = Color.blue          // system blue
    static let proAccent = Color.orange     // system orange
    static let textPrimary = Color.white
    static let textSecondary = Color.secondary
}
enum EGSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}
```

**`ProBadgeView`** — reusable Pro lock indicator:
```
Small orange pill "PRO" + lock icon
Tappable → presents PaywallView as sheet
Used inline in Settings next to locked features
```

---

## 8. BUILD ORDER (PHASES)

Build strictly in this order. Do not jump ahead.

### Phase 0 — Project Setup & Architecture (do first, no UI)
- [ ] Create new Xcode project: macOS, App, SwiftUI, Swift, macOS 14+
- [ ] Set `LSUIElement = YES` in Info.plist (no Dock icon)
- [ ] Add entitlements file with: `com.apple.security.app-sandbox = true`, `com.apple.security.automation.apple-events = true`
- [ ] Create full folder structure matching Section 2 Architecture
- [ ] Implement `DesignTokens.swift`
- [ ] Implement `AppSettings.swift` (all free + pro preference keys)
- [ ] Implement `EntitlementManager.swift` (StoreKit 2, full implementation)
- [ ] Implement all SwiftData models: `BreakRecord`, `BlinkRecord`, `ExerciseRecord`, `CustomReminder`
- [ ] Initialize `ModelContainer` in app entry point

### Phase 1 — Core Timer (no UI yet)
- [ ] `TimerState.swift`
- [ ] `TimerEngine.swift` (actor, full state machine, sleep/wake handling)
- [ ] `TimerEngineDelegate` protocol
- [ ] `MenuBarViewModel.swift` (implements delegate, coordinates all services)
- [ ] Unit-testable: write basic XCTest for state transitions

### Phase 2 — Menu Bar + Popover UI
- [ ] `RingTimerView.swift`
- [ ] `MenuBarLabelView.swift` (icon + countdown)
- [ ] `MenuBarPopoverView.swift` (full FREE layout per Section 3 F6)
- [ ] Wire `MenuBarViewModel` → popover
- [ ] App entry point `EyeGuardianApp.swift` with `MenuBarExtra`

### Phase 3 — Overlays
- [ ] `OverlayManager.swift` (NSWindow creation, all screens, all Spaces)
- [ ] `WarningOverlayView.swift`
- [ ] `BlackoutOverlayView.swift` (with `RingTimerView` countdown ring)
- [ ] `SoundManager.swift`
- [ ] Wire overlays into `MenuBarViewModel` via `TimerEngineDelegate`

### Phase 4 — Blink Reminders
- [ ] `BlinkReminderEngine.swift`
- [ ] `BlinkBannerView.swift`
- [ ] `BlinkFlashView.swift`
- [ ] `BlinkAnimatedEyeView.swift`
- [ ] Wire into `MenuBarViewModel`

### Phase 5 — Onboarding
- [ ] `OnboardingViewModel.swift`
- [ ] `OnboardingView.swift` (5-step wizard with animations per Section 3 F9)
- [ ] First-launch detection via `AppSettings.hasCompletedOnboarding`

### Phase 6 — Settings & Stats (FREE)
- [ ] `SettingsView.swift` (Timer + Blink + Notifications tabs)
- [ ] `StatsView.swift` (today-only free version)
- [ ] `StatsSummaryView.swift` (mini inline in popover)
- [ ] `StatsViewModel.swift`

### Phase 7 — Pro: Paywall & Entitlements
- [ ] `PaywallView.swift`
- [ ] `ProBadgeView.swift`
- [ ] `StoreKitManager.swift` (purchase, restore, transaction listener)
- [ ] Lock all Pro UI behind `EntitlementManager`
- [ ] Add Pro tab to Settings (locked state)

### Phase 8 — Pro: Smart Meeting Detection
- [ ] `MeetingDetector.swift`
- [ ] Add mic entitlement, document in App Review notes
- [ ] Wire into `MenuBarViewModel` (auto-pause logic)
- [ ] Update popover with meeting detection UI

### Phase 9 — Pro: Idle Detection
- [ ] `IdleDetector.swift`
- [ ] Wire into `MenuBarViewModel`
- [ ] Settings controls in Pro tab

### Phase 10 — Pro: Eye Exercises
- [ ] `EyeExerciseEngine.swift`
- [ ] `EyeExerciseOverlayView.swift`
- [ ] Bundle exercise GIF/animation assets
- [ ] Wire into `MenuBarViewModel`
- [ ] `ExerciseRecord` persistence

### Phase 11 — Pro: Advanced Stats
- [ ] Unlock `StatsView` Pro tabs (History + Insights)
- [ ] Swift Charts integration (daily/weekly bar charts, line chart)
- [ ] CSV export function

### Phase 12 — Pro: Apple Health
- [ ] `HealthKitBridge.swift`
- [ ] HealthKit entitlement
- [ ] Permission request in onboarding + Settings
- [ ] Write on every break/exercise completion

### Phase 13 — Pro: Custom Reminders + Schedule Mode
- [ ] Custom reminders CRUD UI in Settings
- [ ] `CustomReminder` engine (independent timer per reminder)
- [ ] Schedule mode UI + enforcement logic
- [ ] Add schedule state to `MenuBarViewModel`

### Phase 14 — Polish & Release Prep
- [ ] App icon (1024x1024 + all sizes)
- [ ] Notarization setup for DMG
- [ ] App Store metadata prep
- [ ] Test on multi-monitor setup
- [ ] Test sleep/wake, fast user switching
- [ ] Accessibility: VoiceOver labels on all controls
- [ ] Memory/CPU profiling in Instruments

---

## 9. KEY IMPLEMENTATION RULES FOR THE AI AGENT

1. **Never use `ObservableObject` or `@Published`** — use `@Observable` (Swift 5.9+ macro) exclusively
2. **Never use `DispatchQueue.main`** — use `@MainActor` and `await MainActor.run {}` instead
3. **Never force unwrap** — use `guard let` or `if let` with meaningful fallbacks
4. **All `UserDefaults` keys** must be defined as `enum SettingsKey: String` — no inline string literals
5. **All `NSWindow` creation** must go through `OverlayManager` — never create overlay windows in views
6. **`TimerEngine` is an actor** — all calls to it from `MenuBarViewModel` must be `await`
7. **SwiftData queries** use `@Query` in views or `ModelContext` in ViewModels — never raw SQL
8. **Error handling:** all `throws` functions caught at ViewModel level, never in views
9. **Pro feature code** is fully written but always starts with `guard EntitlementManager.shared.canUse[Feature] else { return }` — no stub/placeholder code
10. **No third-party dependencies** — use only Apple frameworks (Swift Charts, StoreKit 2, HealthKit, CoreAudio, AVFoundation, SwiftData, SwiftUI)

---

## 10. ACCEPTANCE CRITERIA

The app is complete when:
- [ ] Timer runs accurately (< 1% drift) for 8+ hours without restart
- [ ] Blackout overlay covers all monitors and all Spaces reliably
- [ ] Overlay survives switching to full-screen apps (Terminal, Xcode, games)
- [ ] Sleep/wake correctly pauses and resumes timer
- [ ] Meeting mode (manual + auto) reliably pauses all timers
- [ ] Idle detection pauses timer after configured threshold
- [ ] StoreKit purchase flow works in Sandbox environment
- [ ] Entitlement correctly unlocks all Pro features after purchase
- [ ] Apple Health receives entries after each break (when enabled)
- [ ] All settings persist across app restarts
- [ ] App passes `sandbox-exec` test — no sandbox violations in Console
- [ ] Zero Swift concurrency warnings with `SWIFT_STRICT_CONCURRENCY = complete`
- [ ] Tested on: MacBook (single display), external monitor setup (2 displays), M-series chip

---

*End of EyeGuardian PRD Agent Prompt — v2.0*
*Generated from product requirements session — ready to paste into Cursor / Claude Code / Copilot*
