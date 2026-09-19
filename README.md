# Pomodoro Timer

A simple, cross‑platform Pomodoro timer built with SwiftUI and SwiftData.  
It runs on **iOS** (iPhone/iPad) and **macOS** (menu‑bar app) and provides a clean dark UI, customizable focus/break durations, and native notifications.

## Screenshots

| iOS | macOS (menu bar) |
|-----|------------------|
| [iOS view](Pomodoro%20Timer/Views/PomodoroView.swift) | [macOS menu bar](Pomodoro%20Timer.xcodeproj/project.pbxworkspace) |

*(Replace the placeholders above with actual screenshots of the app.)*

## Features

- **Dual‑platform**: Same codebase works on iOS and macOS.
- **Menu‑bar timer** on macOS with a floating window that can be shown/hidden.
- **Dark‑mode UI** with neon cyan accents.
- **Customizable settings**: focus length, short break, long break, and cycles.
- **Native notifications** to alert when a session ends.
- **Persisted settings** using `SwiftData` (`SettingsStore`).

## Architecture Overview
```shell
Pomodoro Timer
├─ Controllers
│   └─ FloatingTimerController.swift   // macOS window controller
├─ Managers
│   ├─ TimerManager.swift              // Core timer logic, state machine
│   └─ SettingsStore.swift             // Persistence via SwiftData
├─ Models
│   └─ FocusSession.swift              // Data model for a Pomodoro cycle
├─ Services
│   └─ NotificationService.swift      // Local notification handling
├─ Shared
│   └─ Constants.swift                 // Global constants (colors, defaults)
├─ Views
│   ├─ PomodoroView.swift              // Main UI for iOS
│   ├─ SettingsView.swift              // Settings UI (macOS & iOS)
│   └─ CircularProgressView.swift      // Reusable progress circle
└─ PomodoroTimerApp.swift               // App entry point, platform‑specific scenes
```

### Core Components

- **`TimerManager`** – Holds the timer state (`running`, `paused`, `stopped`), countdown logic, and publishes time updates via `@ObservableObject`.
- **`SettingsStore`** – Persists user preferences (focus/break durations, number of cycles) using SwiftData.
- **`NotificationService`** – Requests permission and schedules local notifications when a Pomodoro or break ends.
- **`FloatingTimerController`** – macOS‑only controller that presents a draggable floating window tied to the timer manager.

## Getting Started

### Prerequisites

- Xcode 15+ (Swift 6)
- macOS 14+ or iOS 17+ (targets the latest SDKs)

### Installation

1. Clone the repo:

   ```bash
   git clone https://github.com/yourusername/Pomodoro-Timer.git
   cd Pomodoro-Timer
   ```

2. Open the project:
   ```bash
   open "Pomodoro Timer.xcodeproj"
   ```

3. Build & run:

 * Choose an iOS simulator/device to test the iPhone/iPad UI.
 * Choose “My Mac” scheme to run the macOS menu‑bar version.

### Configuration
The app ships with sensible defaults (25 min focus, 5 min short break, 15 min long break).
You can change them via the Settings window (macOS) or the Settings view (iOS). The values are saved automatically.

## Development
### Project Structure
All UI is SwiftUI based.
Platform‑specific code is gated with #if os(iOS) / #if os(macOS).
The timer runs on a background Timer that publishes updates to the UI.
Notification handling is abstracted in NotificationService.


### Adding Features
New Settings – Extend SettingsStore and update Constants.swift for default values. Add UI controls in SettingsView.swift.
Custom Themes – Modify Constants.swift colors or add a new ColorScheme and inject via .preferredColorScheme.
Audio Alerts – Use AVFoundation inside NotificationService to play a sound when a session ends.

### Testing
Unit tests are located in Pomodoro TimerTests.
UI tests are in Pomodoro TimerUITests.
Run them via Product → Test in Xcode.

### Contributing
Contributions are welcome! Feel free to open an issue or submit a PR.

Fork the repository.
Create a feature branch (git checkout -b feature/my-feature).
Commit your changes with clear messages.
Push to your fork and open a Pull Request.

### License
This project is licensed under the MIT License – see the LICENSE file for details.

### Acknowledgments
Inspired by the classic Pomodoro Technique.
Thanks to the SwiftUI community for excellent documentation and examples.
Happy focusing!
