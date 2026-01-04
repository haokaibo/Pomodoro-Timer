//
//  ContentView.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-01.
//

import SwiftUI
import SwiftData
import Combine

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var manager: TimerManager
    @AppStorage("focusDuration") var focusDuration: Int = 1500
    @Environment(\.modelContext) var context
    
    var body: some View {
           VStack(spacing: 20) {
               // Timer Display
               Text(manager.timeString)
                   .font(.system(size: 60, weight: .thin))
                   .monospacedDigit()
               
               HStack(spacing: 20) {
                   // Play/Pause Button
                   Button(action: startPause) {
                       Image(systemName: manager.isRunning ? "pause.circle.fill" : "play.circle.fill")
                           .font(.system(size: 40))
                   }
                   .buttonStyle(.plain)
                   
                   // Reset Button
                   Button(action: manager.reset) {
                       Image(systemName: "arrow.clockwise.circle")
                           .font(.system(size: 40))
                   }
                   .buttonStyle(.plain)
               }
               
               // Settings
               SettingsLink {
                       Image(systemName: "gearshape.fill")
                           .font(.system(size: 20))
                           .foregroundColor(.gray)
                   }
                   .buttonStyle(.plain) // Keeps the icon looking clean without a box
           }
           .padding()
           // 4. Update the timer display if the user changes settings while timer is stopped
           .onChange(of: manager.focusDuration) { oldValue, newValue in
               if !manager.isRunning {
                   manager.reset()
               }
             }
       }
       
    func saveSession(date: Date, duration: Int, tag: String) {
        let newSession = FocusSession(startTime: Date(), duration: duration, tag: tag)
        context.insert(newSession) // Auto-saves!
    }
    
    func startPause() {
        if manager.isRunning {
            manager.stop()
        } else {
            manager.start()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
