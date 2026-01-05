//
//  Pomodoro_TimerApp.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-01.
//

import SwiftUI
import SwiftData
import UserNotifications // 1. Import UserNotifications

@main
struct PomodoroTimerApp: App {
    // This initializes the manager (and its delegate logic)
    @StateObject private var timerManager = TimerManager()
    
    // Store the controller
    #if os(macOS)
    @State private var windowController: FloatingTimerController?
    @State private var isTimerVisible = true
    #endif

    var body: some Scene {
        // iOS APP entry point
        #if os(iOS)
        WindowGroup {
            PomodoroView(closeAction: nil)
                .environmentObject(timerManager)
                .preferredColorScheme(.dark)
                // 2. Request Notification Permission when iOS app launches
                .onAppear {
                    timerManager.requestNotificationPermission()
                }
        }
        .modelContainer(for: FocusSession.self)
        #endif
    
        #if os(macOS)
        MenuBarExtra {
            // --- Dropdown Menu Items ---
            Button(isTimerVisible ? "Hide Timer" : "Show Timer") {
                windowController?.toggle()
                isTimerVisible.toggle()
            }
            
            Divider()
            
            SettingsLink {
                Text("Settings...")
            }
            
            Divider()
            
            Button("Quit") {
                NSApp.terminate(nil)
            }
            
        } label: {
            // --- Menu Bar Label (Visible at top right) ---
            HStack(spacing: 4) {
                // 1. Icon (Changes based on state)
                Image(systemName: iconForStatus(timerManager.status))
                    .foregroundStyle(Color.flowNeon)
                
                // 2. Text (Rendered as Image to force color)
                if !timerManager.timeString.isEmpty {
                    Text(timerManager.timeString)
                        .monospacedDigit() // Important: Stops text from wiggling
                        .foregroundStyle(Color.flowNeon)
                }
            }
            .onAppear {
                // Initialize the floating window exactly once when the app launches
                if windowController == nil {
                    windowController = FloatingTimerController(
                        timerManager: timerManager,
                        onWindowClosed: {
                            // This runs when the "X" button is clicked
                            isTimerVisible = false
                        })
                    
                    windowController?.show()
                    isTimerVisible = true
                    timerManager.requestNotificationPermission()
                }
            }
            .onChange(of: timerManager.focusDuration) { oldValue, newValue in
                if timerManager.status == .stopped {
                    timerManager.reset()
                }
            }
        }
        .menuBarExtraStyle(.menu) // Standard Dropdown style
        .modelContainer(for: FocusSession.self)
        
        // Standard Settings Window
        Settings {
            SettingsView()
                .environmentObject(timerManager)
                .preferredColorScheme(.dark)
        }
        #endif
    }
    
    // Helper to pick the icon name
    private func iconForStatus(_ status: TimerStatus) -> String {
        switch status {
        case .running: return "timer"
        case .paused:  return "pause.circle"
        case .stopped: return "cup.and.saucer.fill"
        }
    }
}

extension Color {
    // This matches the "Glowing Mint" from your image
    static let flowNeon = Color(red: 0.36, green: 0.93, blue: 0.73)
}
