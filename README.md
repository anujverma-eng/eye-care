# 👁️ EyeGuardian – Eye Care Reminder for macOS

A minimalist macOS **menu bar app** that enforces the **20-20-20-20 rule** to protect your eyes during long coding sessions. Every 20 minutes, the app displays a non-ignorable blackout screen reminding you to rest your eyes for 20 seconds.

---

## ✨ Features

- ⏱️ Configurable work interval & break duration timer
- 🖥️ Full-screen blackout/blur overlay during breaks
- ⏸️ 5-second warning with snooze options (1 / 5 / 10 min)
- 🤝 Meeting Mode — pause reminders during calls
- 👀 Blink reminders between breaks (banner, flash, or animated eye)
- 📊 Compliance stats dashboard (breaks taken, snoozes, streaks)
- 🔔 Optional audio cues

---

## 📋 Requirements

| Requirement | Version         |
|-------------|-----------------|
| **macOS**   | 15.0 or later   |
| **Xcode**   | 16.0 or later   |
| **Swift**   | 6.0             |

---

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd eye-care-reminder
```

### 2. Open the Project in Xcode

You can open it from Terminal:

```bash
open eye-care-reminder.xcodeproj
```

Or manually from Finder:

1. Navigate to the `eye-care-reminder` folder.
2. Double-click **`eye-care-reminder.xcodeproj`** — it will open in Xcode.

---

## 🔨 Building & Running in Xcode

### Step 1 — Select the Run Destination

In the Xcode toolbar (top-center), click the **device/destination selector** (it may say *"My Mac"* by default).

> Make sure **"My Mac"** is selected. This is a macOS app, so no simulator is needed.

### Step 2 — Build & Run

Press **⌘R** (or go to **Product → Run** in the menu bar).

Xcode will:
1. Compile the project.
2. Launch the app.
3. A small **eye icon with a countdown timer** will appear in your **macOS menu bar** (top-right of your screen).

> [!NOTE]
> This is a menu bar–only app. It does **not** open a regular window. Look for the icon in the menu bar after launch.

### Step 3 — Grant Accessibility Permission

On first launch, the onboarding flow will ask for **Accessibility** permission.

1. Click the button in the onboarding screen — it opens **System Settings → Privacy & Security → Accessibility**.
2. Toggle the switch **ON** for **EyeGuardian**.
3. Return to the app.

This permission is required for the break overlay to appear above all windows and full-screen apps.

---

## 📦 Finding the Built `.app` File

If you want the standalone `.app` to share or keep outside of Xcode:

### Option A — From Xcode (Recommended)

1. In Xcode, go to **Product → Show Build Folder in Finder** from the menu bar.
2. Finder will open the build output directory.
3. Navigate into: **`Products → Debug`** (or `Release` if you built for release).
4. You'll see **`eye-care-reminder.app`** — drag it to your **Applications** folder or anywhere you like.

### Option B — Manual Finder Path

The default build location is inside Xcode's DerivedData folder:

```
~/Library/Developer/Xcode/DerivedData/eye-care-reminder-<hash>/Build/Products/Debug/
```

> [!TIP]
> The `<hash>` is auto-generated. Using **Option A** above is the easiest way to get there.

---

## 🏗️ Creating a Release Build

To build an optimized release version:

1. In Xcode, go to **Product → Scheme → Edit Scheme…** (or press **⌘<**).
2. Select **Run** in the left sidebar.
3. Change the **Build Configuration** dropdown from `Debug` to `Release`.
4. Close the dialog and press **⌘R** to build.

The release `.app` will be in the `Products → Release` folder (see [Finding the .app](#-finding-the-built-app-file) above).

---

## 🗂️ Project Structure

```
eye-care-reminder/
├── eye-care-reminder.xcodeproj   # Xcode project file
├── eye-care-reminder/             # Source code
│   ├── eye_care_reminderApp.swift  # App entry point
│   ├── Info.plist
│   ├── Assets.xcassets/
│   ├── Data/                       # Data layer (persistence)
│   ├── Domain/
│   │   ├── Models/                 # Data models (BreakRecord, BlinkRecord, etc.)
│   │   └── Services/               # Business logic (TimerEngine, SoundManager, etc.)
│   └── Presentation/
│       ├── MenuBar/                # Menu bar UI
│       ├── Onboarding/             # First-launch setup flow
│       ├── Overlay/                # Break & warning overlays
│       ├── Blink/                  # Blink reminder visuals
│       ├── Settings/               # Preferences panel
│       └── Stats/                  # Compliance dashboard
├── PRD_V1.md                       # Product requirements (V1)
└── PRD_V1.1.md                     # Product requirements (V1.1 – Blink reminders)
```

---

## 🖱️ How to Use the App

1. **Menu Bar** — After launch, find the countdown timer in the macOS menu bar. Click it to see options.
2. **Onboarding** — On first launch, follow the setup wizard to configure your timer, break style, and permissions.
3. **Settings** — Adjust work interval, break duration, snooze times, blink reminders, and audio from the Settings window.
4. **Meeting Mode** — Toggle from the menu bar to pause all reminders during calls.
5. **Stats** — View your break compliance, snooze counts, and streaks from the Statistics window.

---

## 📄 License

This project is proprietary. All rights reserved.
