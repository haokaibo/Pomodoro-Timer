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
    
    /// Optional callback so higher layers can react to authorization changes.
    var onAuthorizationChange: ((Bool, Error?) -> Void)?
    
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, error in
            DispatchQueue.main.async {
                if let error {
                    print("[NotificationService] Error requesting notification permission: \(error)")
                }
                if granted {
                    print("✅ Notification permission granted")
                } else {
                    print("❌ Notification permission denied or restricted")
                }
                self?.onAuthorizationChange?(granted, error)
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
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[NotificationService] Failed to schedule completion notification: \(error)")
            }
        }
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
