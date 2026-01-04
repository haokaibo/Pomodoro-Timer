//
//  Pomodoro_TimerApp.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-01.
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct Pomodoro_TimerApp: App {
//    var sharedModelContainer: ModelContainer = {
//        let schema = Schema([
//            Item.self,
//        ])
//        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
//
//        do {
//            return try ModelContainer(for: schema, configurations: [modelConfiguration])
//        } catch {
//            fatalError("Could not create ModelContainer: \(error)")
//        }
//    }()
    @StateObject var timerManager: TimerManager = TimerManager()
    
    init() {
        // Notification Authorization
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                    if granted {
                        print("✅ Notification permission granted")
                    } else if let error = error {
                        print("❌ Error requesting permission: \(error.localizedDescription)")
                    } else {
                        print("❌ Notification permission denied")
                    }
                }
    }

    var body: some Scene {
        MenuBarExtra {
            // This is the Dropdown Window
            ContentView()
                .environmentObject(timerManager) // Pass data to the view
        } label: {
            // 2. THIS is the Menu Bar Ticker
            HStack {
                Image(systemName: timerManager.isRunning ? "timer" : "cup.and.saucer.fill")
                
                // Only show the numbers if the timer is running
                if timerManager.isRunning {
                    Text(timerManager.timeString)
                        .monospacedDigit() // Important: Stops text from wiggling
                        .foregroundStyle(Color.flowNeon)
                }
            }
        }
        .menuBarExtraStyle(.window)
        .modelContainer(for: FocusSession.self)

        // Add this specifically for macOS Settings
        Settings {
            SettingsView()
                .frame(width: 300, height: 150)
        }
        
    }
}

extension Color {
    // This matches the "Glowing Mint" from your image
    static let flowNeon = Color(red: 0.36, green: 0.93, blue: 0.73)
}
