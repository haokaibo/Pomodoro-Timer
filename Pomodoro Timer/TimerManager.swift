//
//  TimerManager.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//
import Combine
import SwiftUI
import SwiftData
import UserNotifications

enum TimerStatus {
    case running, paused, stopped
}

class TimerManager: ObservableObject {

    // Shared defaults
    @AppStorage("focusDuration") var focusDuration: TimeInterval = 1500
    
    // Live data
    @Published var timeRemaining: TimeInterval = 1500
    @Published var startTime: Date?
    @Published var status: TimerStatus = .stopped
    @Published var progress: Double = 1.0 // 1.0 = Full, 0.0 = Empty
    @Environment(\.modelContext) var context
    
    private var timer: AnyCancellable?
    
    init() {
        // TODO:
        // We manually read UserDefaults to set the initial state correctly
        // let savedValue = UserDefaults.standard.integer(forKey: "focusDuration")
        
        // Initialize with saved duration
        self.timeRemaining = focusDuration
        self.progress = 1.0
    }
    
    func start() {
        guard status != .running else { return }
        status = .running
        
        startTime = Date()
        // Create the timer publisher
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func pause() {
        status = .paused
        timer?.cancel()
    }
    
    func stop() {
        status = .stopped
        timer?.cancel()
        timeRemaining = focusDuration
    }
    
    func reset() {
        stop()
        timeRemaining = focusDuration
        progress = 1.0
    }
    
    private func tick() {
        if timeRemaining > 0 {
            // Using withAnimation here ensures the progress ring moves smoothly
            withAnimation(.linear(duration: 1.0)) {
                timeRemaining -= 1
                progress = timeRemaining / focusDuration
            }
        } else {
            reset()
            sendNotification()
        }
    }
    
    private func saveSession(date: Date, duration: Int, tag: String) {
        let newSession = FocusSession(startTime: Date(), duration: duration, tag: tag)
        context.insert(newSession) // Auto-saves!
    }
    
    // 3. Move the notification logic INSIDE this class
    private func sendNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Session Complete"
        content.body = "Great job! Time to take a break."
        content.sound = UNNotificationSound.default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error showing notification: \(error.localizedDescription)")
            }
        }
    }
    
    var minutesString: String {
        let minutes = Int(timeRemaining) / 60
        return String(format: "%02d", minutes)
    }
    
    var secondsString: String {
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d", seconds)
    }
    
    // Helper to format string "25:00"
    var timeString: String {
        return minutesString + ":" + secondsString
    }
    
    // Calculates the 0.0-1.0 progress for the outer "seconds" ring
    var secondsRingProgress: Double {
        let seconds = timeRemaining.truncatingRemainder(dividingBy: 60)
        // If it is exactly on the minute (00), show full ring, otherwise show fraction
        return (seconds == 0 && status != .stopped) ? 1.0 : seconds / 60.0
    }
}

