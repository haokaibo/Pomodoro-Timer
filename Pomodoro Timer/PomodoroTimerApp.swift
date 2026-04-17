//
//  Pomodoro_TimerApp.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-01.
//

import SwiftUI
import SwiftData
import UserNotifications
#if os(macOS)
import AppKit
#endif

@main
struct PomodoroTimerApp: App {
    // This initializes the manager (and its delegate logic)
    @State private var timerManager = TimerManager()
    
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
                .environment(timerManager)
                .preferredColorScheme(.dark)
        }
        #endif
    
        #if os(macOS)
        MenuBarExtra {
            Button(isTimerVisible ? "Hide Timer" : "Show Timer") {
                windowController?.toggle()
                isTimerVisible.toggle()
            }
            
            Divider()
            
            OpenSettingsButton {
                Text("Settings...")
            }
            
            Divider()
            
            Button("Quit") {
                NSApp.terminate(nil)
            }
            
        } label: {
            HStack(spacing: 4) {
                Image(systemName: iconForStatus(timerManager.status))
                    .foregroundStyle(Color.neonCyan)
                
                if !timerManager.timeString.isEmpty {
                    Text(timerManager.timeString)
                        .monospacedDigit() // Important: Stops text from wiggling
                        .foregroundStyle(Color.neonCyan)
                }
            }
            .onAppear {
                if windowController == nil {
                    windowController = FloatingTimerController(
                        timerManager: timerManager,
                        onWindowClosed: {
                            isTimerVisible = false
                        })
                    
                    windowController?.show()
                    isTimerVisible = true
                }
            }
            .onChange(of: timerManager.focusDuration) { oldValue, newValue in
                if timerManager.status == .stopped {
                    timerManager.reset()
                }
            }
        }
        .menuBarExtraStyle(.menu) // Standard Dropdown style
        
        // Standard Settings Window
        Settings {
            SettingsView()
                .environment(timerManager)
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

#if os(macOS)
private struct OpenSettingsButton<Label: View>: View {
    @Environment(\.openSettings) private var openSettings
    @ViewBuilder let label: () -> Label

    var body: some View {
        Button(action: openSettingsWindow) {
            label()
        }
    }

    private func openSettingsWindow() {
        NSApp.activate(ignoringOtherApps: true)
        openSettings()
        NSApp.activate(ignoringOtherApps: true)
    }
}
#endif
