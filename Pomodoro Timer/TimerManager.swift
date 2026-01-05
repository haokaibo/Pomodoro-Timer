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

    // 1. AppStorage holds the "Source of Truth" in total seconds
    @AppStorage("focusDuration") var focusDuration: TimeInterval = 1500 {
        didSet {
            // 2. Observer: If the user changes settings while timer is stopped,
            // update the display immediately.
            if status == .stopped {
                timeLeft = focusDuration
                progress = 1.0
            }
        }
    }
    
    // 3. Computed Properties for your Settings Picker
    // Bind your SettingsView pickers to these variables.
    var settingsMinutes: Int {
        get { Int(focusDuration) / 60 }
        set {
            let newDuration = TimeInterval((newValue * 60) + settingsSeconds)
            focusDuration = newDuration
        }
    }
    
    var settingsSeconds: Int {
        get { Int(focusDuration) % 60 }
        set {
            let newDuration = TimeInterval((settingsMinutes * 60) + newValue)
            focusDuration = newDuration
        }
    }
    
    // Live data
    @Published var timeLeft: TimeInterval = 1500
    @Published var startTime: Date?
    @Published var status: TimerStatus = .stopped
    @Published var progress: Double = 1.0 // 1.0 = Full, 0.0 = Empty
    
    // NOTE: @Environment cannot be used inside a class. It only works in Views.
    // To save data, pass the ModelContext from the View to the save function.
    // @Environment(\.modelContext) var context
    
    private var timer: AnyCancellable?
    
    init() {
        // Initialize with the saved duration from AppStorage
        self.timeLeft = UserDefaults.standard.double(forKey: "focusDuration")
        // Handle edge case where default might be 0 if key doesn't exist yet
        if self.timeLeft == 0 { self.timeLeft = 1500 }
        self.progress = 1.0
    }
    
    func start() {
        guard status != .running else { return }
        
        // Prevent starting if duration is 0
        if timeLeft <= 0 && status == .stopped {
            timeLeft = focusDuration
        }
        
        status = .running
        startTime = Date()
        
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
    
    
    func reset() {
        status = .stopped
        timer?.cancel()
        timeLeft = focusDuration
        progress = 1.0
    }
    
    private func tick() {
        if timeLeft > 0 {
            // Instant update of logic values.
            // The View handles the smooth animation via .animation(.linear, value: ...)
            timeLeft -= 1
            progress = timeLeft / focusDuration
        } else {
            reset()
            sendNotification()
            // saveSession() -- Call this here if you have a reference to Context
        }
    }
    
    // Update this signature to accept Context from the View
    func saveSession(context: ModelContext, duration: Int, tag: String) {
        let newSession = FocusSession(startTime: Date(), duration: duration, tag: tag)
        context.insert(newSession)
    }
    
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
        let minutes = Int(timeLeft) / 60
        return String(format: "%02d", minutes)
    }
    
    var secondsString: String {
        let seconds = Int(timeLeft) % 60
        return String(format: "%02d", seconds)
    }
    
    var timeString: String {
        return minutesString + ":" + secondsString
    }
    
    var secondsRingProgress: Double {
        let seconds = timeLeft.truncatingRemainder(dividingBy: 60)
        return (seconds == 0 && status != .stopped) ? 0.0 : seconds / 60.0
    }
}
