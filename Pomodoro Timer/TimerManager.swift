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
    
    private var endTime: Date?
    private var timer: AnyCancellable?
    private let notificationID = "PomodoroTimerEnd"
    
    override init() {
        super.init()
        self.timeLeft = UserDefaults.standard.double(forKey: "focusDuration")
        if self.timeLeft == 0 { self.timeLeft = 1500 }
        self.progress = 1.0
        
        // Setup Delegate
        UNUserNotificationCenter.current().delegate = self
        requestNotificationPermission()
        
        setupLifecycleObserver()
    }
    
    private func setupLifecycleObserver() {
        #if os(iOS)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appWillTerminate), name: UIApplication.willTerminateNotification, object: nil)
        #elseif os(macOS)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: NSApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appWillTerminate), name: NSApplication.willTerminateNotification, object: nil)
        #endif
    }
    
    @objc private func appDidBecomeActive() {
        if status == .running {
            tick()
        }
    }
    
    // 3. NEW: Handle App Quit
    @objc private func appWillTerminate() {
        print("App is quitting - Cancelling pending notifications.")
        cancelNotification()
    }
    
    // MARK: - Timer Actions
    
    func start() {
        guard status != .running else { return }
        
        if timeLeft <= 0 && status == .stopped {
            timeLeft = focusDuration
        }
        
        status = .running
        endTime = Date().addingTimeInterval(timeLeft)
        
        // 1. Keep Screen On
        toggleIdleTimer(true)
        
        // Schedule the background safety notification
        scheduleNotification(seconds: timeLeft)
        
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func pause() {
        status = .paused
        timer?.cancel()
        cancelNotification() // Cancel pending if manually paused
        endTime = nil
        toggleIdleTimer(false)
    }
    
    func reset() {
        // We use a private internal stop to avoid recursion issues
        internalStop(shouldCancelNotification: true)
        timeLeft = focusDuration
        progress = 1.0
    }
    
    func stop() {
        internalStop(shouldCancelNotification: true)
    }
    
    // Internal helper to control whether we kill the notification
    private func internalStop(shouldCancelNotification: Bool) {
        status = .stopped
        timer?.cancel()
        endTime = nil
        
        toggleIdleTimer(false)

        if shouldCancelNotification {
            cancelNotification()
        }
    }
    
    // MARK: - Screen Wake Logic (iOS Only)
    private func toggleIdleTimer(_ on: Bool) {
        #if os(iOS)
        // isIdleTimerDisabled = true means "Don't sleep"
        UIApplication.shared.isIdleTimerDisabled = on
        #endif
    }
    
    // MARK: - The Logic Fix
    private func tick() {
        guard let endTime = endTime else { return }
        
        let remaining = endTime.timeIntervalSinceNow
        
        if remaining > 0 {
            timeLeft = remaining
            progress = timeLeft / focusDuration
        } else {
            // --- FIX IS HERE ---
            // The timer finished naturally.
            // 1. Do NOT call cancelNotification().
            // 2. Stop the timer logic, but leave the notification alone so it delivers.
            
            internalStop(shouldCancelNotification: false)
            
            // 3. Reset the UI for the next run
            timeLeft = focusDuration
            progress = 1.0
            
            // 4. Force a "Foreground" notification just in case the scheduled one drifted
            // This ensures you see it while debugging on Mac
//            sendImmediateNotification()
        }
    }
    
    // MARK: - Notification Logic
    
    private func scheduleNotification(seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "Session Complete"
        content.body = "Great job! Time to take a break."
        content.sound = UNNotificationSound.default
        content.interruptionLevel = .active
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    // Added this helper to ensure notification fires if app is open
    private func sendImmediateNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Session Complete"
        content.body = "Great job! Time to take a break."
        content.sound = UNNotificationSound.default
        content.interruptionLevel = .active
        
        // TimeInterval 0.1 means "basically now"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }
    
    // MARK: - Delegate (Foreground Handling)
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("🔔 Notification presenting in foreground!")
        // .banner is required for macOS to show the popup
        completionHandler([.banner, .sound, .list])
    }
    
    // MARK: - Formatters & Permissions
    
    var minutesString: String { String(format: "%02d", Int(timeLeft) / 60) }
    var secondsString: String { String(format: "%02d", Int(timeLeft) % 60) }
    var timeString: String { minutesString + ":" + secondsString }
    
    var secondsRingProgress: Double {
        let seconds = timeLeft.truncatingRemainder(dividingBy: 60)
        return (seconds == 0 && status != .stopped) ? 0.0 : seconds / 60.0
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if granted { print("✅ Permission granted") }
                else { print("❌ Permission denied") }
            }
        }
    }
}
