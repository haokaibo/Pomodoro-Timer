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
    @AppStorage("focusDuration") var focusDuration: Int = 1500
    
    // Live data
    @Published var timeRemaining: Int = 1500
    @Published var startTime: Date?
    @Published var status: TimerStatus = .stopped
    @Environment(\.modelContext) var context
    
    private var timer: AnyCancellable?
    
    init() {
        // TODO:
        // We manually read UserDefaults to set the initial state correctly
        // let savedValue = UserDefaults.standard.integer(forKey: "focusDuration")
        
        // Initialize with saved duration
        timeRemaining = focusDuration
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
    }
    
    private func tick() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            stop()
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
    
    // Helper to format string "25:00"
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

