//
//  NotificationService.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-05.
//

import Foundation
import UserNotifications

/// Manages user notifications for timer completion
class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    private let notificationID = "PomodoroTimerEnd"
    
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Notification permission granted")
                } else {
                    print("❌ Notification permission denied")
                }
            }
        }
    }
    
    func scheduleCompletion(after seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "Session Complete"
        content.body = "Great job! Time to take a break."
        content.sound = UNNotificationSound.default
        content.interruptionLevel = .active
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelPendingNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        print("🔔 Notification presenting in foreground!")
        completionHandler([.banner, .sound, .list])
    }
}
