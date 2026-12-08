# Pomodoro Timer

A minimal, always-on-top Pomodoro timer built with SwiftUI. It runs as a **macOS menu-bar widget** (floating panel) and also ships an **iOS** target from the same codebase, with a dark neon UI, a circular progress ring, and configurable focus durations.

## Features

- **Always-on-top floating panel** (macOS) — an `NSPanel` at the `.floating` level that stays visible on every Space and alongside full-screen apps.
- **Menu-bar timer** — the `MenuBarExtra` label shows live remaining time and a status icon (▶ timer / ⏸ paused / ☕ finished), with Show/Hide Timer, Settings…, and Quit in the dropdown.
- **Neon dark UI** — a glowing cyan circular progress ring with split minutes/seconds typography.
- **Customizable duration** — set focus length by minutes and seconds (0–120 min, 0–59 s) or pick one of six quick presets: **5, 15, 25, 30, 45, 60 min**.
- **Immediate apply** — duration changes take effect right away whenever the timer is stopped.
- **Session notifications** — a local notification is scheduled for the end of the session and cancelled if the timer is paused, reset, or stopped early.
- **Accurate countdown** — timing is anchored to an absolute end date (not tick counting), so it stays correct across app activation and sleep, and is reconciled when the app becomes active again.
- **Drag anywhere** — an explicit `WindowDragArea` handle lets you move the panel by its background.
- **Persisted settings** — the chosen duration survives relaunches.

## Screenshots

| Floating Timer | Timer Settings |
| --- | --- |
| ![Floating timer](docs/screenshots/timer.png) | ![Timer settings](docs/screenshots/settings.png) |

## Requirements

| | |
| --- | --- |
| Xcode | 26 or newer (Swift 5 language mode) |
| macOS deployment target | 15.6 |
| iOS deployment target | 26.2 |
| Frameworks | SwiftUI, AppKit (`NSPanel` / `MenuBarExtra`), UserNotifications |

## Getting Started

```bash
git clone https://github.com/haokaibo/Pomodoro-Timer.git
cd Pomodoro-Timer
open "Pomodoro Timer.xcodeproj"
```

Then in Xcode:

- Select the **My Mac** destination and run — the app starts in the menu bar and shows the floating timer panel.
- Select an **iOS simulator or device** and run — the same `PomodoroView` is presented full-screen in dark mode.

### Usage

1. The panel opens centered on screen, showing the full focus duration (25:00 by default).
2. Click the **▶ / ⏸** button to start or pause; **↺** resets to the configured duration.
3. Click **⚙** (or **Settings…** in the menu-bar dropdown) to change the focus duration, either with the minute/second steppers or a quick preset. Changes apply immediately while the timer is stopped.
4. When the session ends, a notification fires and the ring shows the completed state.
5. Hide or re-show the panel from the menu-bar dropdown, or quit the app from there.

## Project Structure

```text
Pomodoro Timer
├─ PomodoroTimerApp.swift          # Entry point: iOS WindowGroup, macOS MenuBarExtra + Settings scene
├─ Controllers
│  └─ FloatingTimerController.swift  # macOS floating NSPanel hosting PomodoroView
├─ Managers
│  ├─ TimerManager.swift           # Timer state machine, tick loop, progress, lifecycle
│  └─ SettingsStore.swift          # Persisted focus duration (UserDefaults)
├─ Models
│  └─ FocusSession.swift           # Session model
├─ Services
│  └─ NotificationService.swift    # Local notification scheduling & delegate
├─ Shared
│  └─ Constants.swift              # Neon palette, per-platform UI metrics, view helpers
├─ Views
│  ├─ PomodoroView.swift           # Timer UI (ring, time label, controls)
│  ├─ SettingsView.swift           # macOS & iOS settings layouts, quick presets
│  ├─ CircularProgressView.swift   # Reusable progress ring
│  └─ WindowDragArea.swift         # Transparent background drag handle (macOS)
├─ Assets.xcassets                 # App icon & accent color
├─ Pomodoro TimerTests/            # Unit tests
├─ Pomodoro TimerUITests/          # UI tests
└─ .github/workflows/release.yml   # Tag-triggered macOS build & GitHub Release
```

### Core Components

- **`TimerManager`** (`@Observable`) — owns `status` (`.running` / `.paused` / `.stopped`), `timeLeft`, and `progress`. It ticks every 0.1 s against a stored `endTime`, exposes `start() / pause() / reset() / stop()` and formatted `timeString`, and forwards duration changes to the settings store.
- **`SettingsStore`** (`@Observable`) — single source of truth for `focusDuration` in seconds, with `settingsMinutes` / `settingsSeconds` accessors and `UserDefaults` persistence.
- **`NotificationService`** — requests authorization, schedules a completion notification for a given delay, and cancels pending notifications when a session is interrupted.
- **`FloatingTimerController`** — builds a borderless, transparent, non-activating `NSPanel` (`.floating` level, joins all Spaces), hosts `PomodoroView` via `NSHostingView`, and supports `show() / hide() / toggle()`.
- **`Constants.swift`** — all visual tuning lives here: `Color.neonCyan`, `Color.darkBg`, and per-platform sizes in `UIConfig` (ring size, font sizes, control button sizes, settings window dimensions).

Platform code is gated with `#if os(iOS)` / `#if os(macOS)`; the shared views adapt their metrics through `UIConfig`.

## Building a Release

The GitHub Actions workflow `.github/workflows/release.yml` runs on any `v*` tag (or manually):

```bash
git tag v1.0.0
git push origin v1.0.0
```

It builds the Release configuration for `macOS`, ad-hoc signs the app, zips `Pomodoro Timer.app`, and attaches it to a GitHub Release. See [SETUP.GUIDE.md](SETUP.GUIDE.md) for the initial setup notes.

## Testing

```bash
# Unit tests
xcodebuild test -project "Pomodoro Timer.xcodeproj" -scheme "Pomodoro Timer" -destination 'platform=macOS'

# UI tests
xcodebuild test -project "Pomodoro Timer.xcodeproj" -scheme "Pomodoro Timer" -destination 'platform=macOS'
```

Or simply press <kbd>⌘U</kbd> in Xcode. Unit tests live in `Pomodoro TimerTests`, UI tests in `Pomodoro TimerUITests`.

## Roadmap Ideas

- Short/long break cycles and automatic session switching with configurable intervals
- Completion sound via `AVFoundation` in addition to notifications
- Launch at login and remembering the panel's last position
- Menu-bar-only mode with no floating panel
- Session history and daily focus statistics

## Contributing

1. Fork the repository.
2. Create a branch: `git checkout -b feature/my-feature`.
3. Commit with clear messages.
4. Open a Pull Request.

Bug reports and feature requests are welcome via GitHub Issues.

## Acknowledgements

Inspired by the classic [Pomodoro Technique](https://en.wikipedia.org/wiki/Pomodoro_Technique) by Francesco Cirillo. Built with SwiftUI and AppKit.

## License

Released under the [MIT License](LICENSE).
