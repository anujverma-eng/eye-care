Eye Care Reminder App - macOS
TL;DR
A minimalist macOS menu bar app for software engineers like Anuj who spend 12+ hours a day at their screen and need help enforcing the 20-20-20-20 rule. The app delivers non-ignorable, configurable reminders with forced blackout screens and snooze options, manual meeting mode, and basic habit tracking to protect eye health and reduce digital eye strain.

Goals
Business Goals
Build a fully functional macOS menu bar app within 2-3 weeks.
Maintain clean, extensible code and modular architecture for future Android and Windows expansion.
Guarantee stability and reliability suitable for daily prolonged use.
Lay groundwork for future premium features, analytics, and cross-device syncing.
User Goals
Significantly reduce eye strain and fatigue from prolonged coding sessions.
Enforce discipline in following the 20-20-20-20 rule, even when deep in work.
Track compliance and build awareness of personal eye care habits.
Configure reminders and timers to fit individual work routines.
Avoid disrupting critical meetings or presentations (via manual "meeting mode").
Non-Goals
No browser extension or in-browser solution in the first version.
No automatic detection of active meetings, video/audio usage, or screen sharing (planned for V2).
No support for platforms other than macOS in V1.
User Stories
Persona:
Anuj – Software Engineer, works 12+ hours on a MacBook Pro, codes mainly in dark mode, suffers from eye strain, ignores gentle reminders, and wants a system to enforce real breaks.

As Anuj, I want to set a custom work interval and break duration, so that the reminders follow my personal workflow.
As Anuj, I want a non-ignorable, forced break (black/blurred screen), so that I actually step away from my work.
As Anuj, I want a 5-second warning before the automatic blackout, so I get a chance to snooze if I'm at a critical moment.
As Anuj, I want snooze options (1/5/10 minutes, configurable), so I can delay breaks when necessary.
As Anuj, I want to manually pause the system during meetings with a "meeting mode," so that presentations and video calls aren't interrupted.
As Anuj, I want a simple menu bar interface where I can see the countdown and manage settings quickly.
As Anuj, I want to review statistics on my break-taking and snoozing, so I can track improvements in discipline.
Functional Requirements
Core Timer Engine (Priority: High)
20-minute default countdown, fully user-configurable (work and break intervals).
Timer persists in background and survives app sleep/wake events.
Accurate countdown visible in menu bar.
Reminder & Break Enforcement (Priority: High)
5-second countdown warning overlay with visible snooze buttons (1/5/10 mins, all configurable).
Forced 20-second blackout or blur overlay (user can select) covering all app windows.
Break overlay includes clear instructions: "Close your eyes, look 20 feet away, blink 20 times."
Countdown displayed during break.
User Controls & Menu Bar UI (Priority: High)
Minimal menu bar icon showing countdown timer (mm:ss).
Quick access to pause (meeting mode), resume, and open settings.
Visual cue for meeting mode activation (icon change or color).
Settings & Customization (Priority: Medium)
Preferences panel to adjust work timer, break duration, snooze intervals, blackout vs blur, and overlay instructions.
Option to enable/disable audio notification.
Meeting Mode (Priority: Medium)
Toggle in menu bar and/or shortcut to pause all timers during meetings.
Usage Tracking (Priority: Medium)
Local basic tracking: breaks taken, snoozes used, compliance percentage.
Simple dashboard accessible from menu bar.
User Experience
Entry Point & First-Time User Experience

User downloads and installs the app on macOS.
On first launch, an onboarding splash screen welcomes the user and briefly explains the 20-20-20-20 rule and why forced breaks matter.
Permission Request Flow:
Screen 1 (Welcome): Brief intro to the 20-20-20-20 rule, why the app exists, and what to expect.
Screen 2 (Accessibility Permission): Explain why Accessibility permission is required: "To show break reminders over all apps (including full-screen), we need Accessibility access." Include a button that opens System Settings > Privacy & Security > Accessibility.
Screen 3 (Notification Permission): Request standard macOS notification permission for optional audio/banner alerts when breaks start. User can skip this if they prefer silent mode.
Screen 4 (Timer Configuration): Set work interval (default 20 min), break duration (default 20 sec), snooze options (default 1/5/10 min), and blackout vs blur preference.
Screen 5 (Ready to Start): Summary of settings with "Start Protecting My Eyes" button.
After onboarding, menu bar icon appears and timer starts automatically.
User can revisit all settings anytime from menu bar.
Core Experience

Step 1: User notices menu bar icon with countdown, showing time left until next eye break.
UI design: unobtrusive, monochrome, fits with macOS system style.
Step 2: Timer reaches 0:00; 5-second warning overlay appears over all windows—notification: "Break in 5 seconds," with snooze buttons (1/5/10 mins, or custom).
If snooze is clicked, timer postpones by chosen increment and returns to countdown.
If no snooze, transition continues to enforced break.
Step 3: 20-second blackout/blur overlay fills the entire screen (including all Spaces/Desktops), with a clear countdown.
Eye care instructions displayed: "Rest your eyes: close them, look 20ft away, blink 20 times."
Option (configurable in settings): gentle audio cue or vibration when break starts/ends.
Step 4: After 20 secs, overlay disappears, timer resets, and user returns to work.
Compliance and snooze statistics are updated.
Step 5: At any point, user can click menu bar icon to:
Pause/resume all reminders (for meetings—manual meeting mode)
Change timer/break/snooze settings
View compliance stats
Advanced Features & Edge Cases

If system is locked, sleeping, or screen is not active, timer pauses and resumes appropriately.
App cannot be easily quit or disabled during enforced breaks, unless user explicitly stops it via menu.
Visual and accessibility options for color schemes, overlay transparency, option for dark/light mode.
All timer, snooze, and break settings are user-configurable from the start.
UI/UX Highlights

Menu bar app: clean, minimal icon, clear countdown.
Overlays: high-contrast, accessible colors, support for dark mode.
Accessibility: VoiceOver support, keyboard navigation for all controls.
Responsive resizing/scaling for different display sizes.
Simple, distraction-free experience—no analytics popups, no signup required.
Narrative
Anuj, a dedicated software engineer, spends marathon sessions debugging code and building features for clients. Over the months, his eyes have grown weary—dry, strained, sometimes painful. The optometrist reminds him yet again: “You must follow the 20-20-20-20 rule if you want to keep your eye number from climbing.”

But Anuj is human—when deep in flow, he ignores gentle pings and reminders. He knows what he’s supposed to do, but the demands of coding, plus the habit of just clicking away popups, makes compliance slip.

Enter the Eye Care Reminder App. After installation, his Mac menu bar shows a small, subtle countdown. Anuj is coding in dark mode as usual when, right at the 20-minute mark, a full-screen warning gently counts down, letting him snooze if he’s nearly finished. The first time, intent on shipping a feature, he delays the break. The next reminder, though, the blackout hits. For 20 seconds, his screen is replaced with instructions—and, with a reluctant sigh, Anuj actually rests his eyes.

Within a week, he’s taking real breaks—no more cheating. His headaches lessen, his eyes feel less dry, and he enjoys reviewing his growing “compliance streak” statistics. What started as forced discipline becomes genuine habit—and his eye health finally gets the priority it deserves.

Success Metrics


Metric	Target/Measurement
Breaks taken per day	20+ (display average in stats)
Compliance rate	80%+ (breaks taken vs snoozes/ignored)
Snooze events per session	< 4 per workday (track trend)
Uptime	> 99% session stability
Timer accuracy	< 1% drift/deviation from real time
Crash rate during blackout	0 incidents per release
User-Centric Metrics
Breaks taken per user per workday
Compliance ratio (breaks enforced vs. snoozed or missed)
Reduction in subjective eye strain (user self-rating, optional)
User-configured timer changes/adherence to recommendations
Business Metrics
Completed within 2-3 week timeframe
No critical bugs in daily use (>99% app uptime)
(For future) Extensibility for premium features/cross-platform launch
Technical Metrics
Accurate timer function across sleep/wake/screensaver events
Overlay and blackout performance (lag-free)
No crashes or critical errors, especially during screen overlays
Tracking Plan
App launch/quit
Timer start/stop/pause events
Warning overlay display, snoozes (which option selected)
Blackout screen start and completion
Meeting mode activation/deactivation
Settings changes (especially timer/snooze durations)
Compliance stats updates
Technical Considerations
Technical Needs
macOS-native app developed using Swift/SwiftUI.
Custom timer engine, persistent in background, resistant to app/hardware sleep.
Menu bar (NSStatusItem) UI, lightweight and always visible.
Overlay windows for warning and blackout—topmost, covers all screens and Spaces.
Required System Permissions:
Accessibility (AX) API: Essential for displaying overlay windows above all apps, including full-screen mode. App must request this during onboarding and gracefully handle denial (show instructions to manually enable).
Notifications: Optional but recommended for audio/banner alerts. Use standard UserNotifications framework.
Local storage for all user settings and compliance stats (use system sandbox/Data Protection APIs).
User settings UI: modal prefs window, accessible from menu bar.
Permission Handling: If Accessibility is denied, show a persistent banner in menu bar with instructions. App should periodically check permission status and prompt re-enablement if revoked.
Integration Points
System permissions for screen overlays and notifications (handle privacy prompts gracefully).
Consider placeholder hooks for future meeting/event detection integrations.
Data Storage & Privacy
All data (timers, stats, settings) stored locally in user profile.
No network sync or analytics in v1.
Fully GDPR-compliant out of box: all usage data is private and easily exportable or erasable.
Scalability & Performance
Optimized for single-user, single-machine use.
Overlay code efficient enough not to introduce UI lag, even on multi-monitor setups.
Future-proofing: loosely coupled timer/store/overlay logic for later cross-platform migration.
Potential Challenges
Ensuring overlays work across all Spaces and multi-monitor configurations.
Handling system sleep/wake, screen lock edge cases without timer errors.
Avoiding accidental override or easy "force quit" during enforced breaks.
Accessibility for vision-impaired/deaf users (customizable cues, keyboard accessibility).
Milestones & Sequencing
Project Estimate
Medium: 2-3 weeks (core V1, solo developer)
Team Size & Composition
Extra-small: 1 person (Anuj) handling all roles (Product, Engineering, Design)
Suggested Phases
Phase 1: Timer Engine, Menu Bar UI, Onboarding & Permissions (Week 1)

Key Deliverables:
Complete onboarding flow with 5 screens (welcome, permissions, config, ready)
Accessibility and Notification permission request handling
Working menu bar app with persistent countdown timer
Preferences/settings window for configurable timers
Dependencies:
macOS dev environment set up
Test with System Integrity Protection (SIP) enabled to ensure permission flow works correctly
Phase 2: Warning Overlay, Blackout Overlay, Snooze Logic (Week 2)

Key Deliverables:
5-second pre-break overlay with snooze buttons
Forced blackout/blur overlay for break duration
Snooze logic and menu bar countdown integration
Dependencies:
Completion of timer/menu bar foundation
Phase 3: Meeting Mode, Usage Tracking, Polish, Testing (Week 3)

Key Deliverables:
Manual “meeting mode” toggle in menu bar and timer pause logic
Local stats and compliance tracking; basic stats dashboard in menu
UI/UX polish, accessibility improvements, code cleanup
Manual/automated testing of edge cases (sleep/wake, multi-monitor)
Dependencies:
Core features from Phases 1 and 2 implemented
End result:
A reliable, minimal, and deeply useful eye-care habit enforcer for software engineers on macOS, laying a solid foundation for future expansion and feature growth.