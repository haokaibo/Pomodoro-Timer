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

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

enum TimerStatus {
    case running, paused, stopped
}

class TimerManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {

    // Shared defaults
    @AppStorage("focusDuration") var focusDuration: TimeInterval = 1500 {
        didSet {
            if status == .stopped {
                timeLeft = focusDuration
                progress = 1.0
            }
        }
    }
    
    var settingsMinutes: Int {
        get { Int(focusDuration) / 60 }
        set { focusDuration = TimeInterval((newValue * 60) + settingsSeconds) }
    }
    
    var settingsSeconds: Int {
        get { Int(focusDuration) % 60 }
        set { focusDuration = TimeInterval((settingsMinutes * 60) + newValue) }
    }
    
    // Live data
    @Published var timeLeft: TimeInterval = 1500
    @Published var status: TimerStatus = .stopped
    @Published var progress: Double = 1.0
    
    // 1. New Property: The specific time the timer SHOULD end
    private var endTime: Date?
    private var timer: AnyCancellable?
    private let notificationID = "PomodoroTimerEnd"
    
    override init() {
        super.init()
        self.timeLeft = UserDefaults.standard.double(forKey: "focusDuration")
        if self.timeLeft == 0 { self.timeLeft = 1500 }
        self.progress = 1.0
        
        requestNotificationPermission()
        UNUserNotificationCenter.current().delegate = self
        
        // 2. Setup Lifecycle Observer (Forces update when app opens)
        setupLifecycleObserver()
    }
    
    private func setupLifecycleObserver() {
        #if os(iOS)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        #elseif os(macOS)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: NSApplication.didBecomeActiveNotification, object: nil)
        #endif
    }
    
    @objc private func appDidBecomeActive() {
        // Force a check immediately when user opens the app
        if status == .running {
            tick()
        }
    }
    
    // MARK: - Timer Actions
    
    func start() {
        guard status != .running else { return }
        
        if timeLeft <= 0 && status == .stopped {
            timeLeft = focusDuration
        }
        
        status = .running
        
        // 3. Set the target end time based on current timeLeft
        endTime = Date().addingTimeInterval(timeLeft)
        
        scheduleNotification(seconds: timeLeft)
        
        timer = Timer.publish(every: 0.1, on: .main, in: .common) // Ticking faster (0.1s) makes UI smoother
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func pause() {
        status = .paused
        timer?.cancel()
        cancelNotification()
        // We clear endTime because pausing shifts the target time
        endTime = nil
    }
    
    func reset() {
        stop()
        timeLeft = focusDuration
        progress = 1.0
    }
    
    func stop() {
        status = .stopped
        timer?.cancel()
        cancelNotification()
        endTime = nil
    }
    
    // 4. Updated Logic: Calculate remaining time using Date()
    private func tick() {
        guard let endTime = endTime else { return }
        
        // Calculate real difference
        let remaining = endTime.timeIntervalSinceNow
        
        if remaining > 0 {
            timeLeft = remaining
            progress = timeLeft / focusDuration
        } else {
            // Time is up (or passed while in background)
            reset()
        }
    }
    
    // MARK: - Notification Logic
    
    private func scheduleNotification(seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "Session Complete"
        content.body = "Great job! Time to take a break."
        content.sound = UNNotificationSound.default
        content.interruptionLevel = .timeSensitive
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
    
    // MARK: - Formatters
    
    var minutesString: String { String(format: "%02d", Int(timeLeft) / 60) }
    var secondsString: String { String(format: "%02d", Int(timeLeft) % 60) }
    var timeString: String { minutesString + ":" + secondsString }
    
    var secondsRingProgress: Double {
        let seconds = timeLeft.truncatingRemainder(dividingBy: 60)
        return (seconds == 0 && status != .stopped) ? 0.0 : seconds / 60.0
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
}
