//
//  TimerManager.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI
import SwiftData
import Observation

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

enum TimerStatus {
    case running, paused, stopped
}

/// Manages timer state and controls
@Observable
class TimerManager {
    enum NotificationStatus: Equatable {
        case unknown
        case granted
        case denied
        case error(String)
        
        static func == (lhs: NotificationStatus, rhs: NotificationStatus) -> Bool {
            switch (lhs, rhs) {
            case (.unknown, .unknown), (.granted, .granted), (.denied, .denied):
                return true
            case (.error, .error):
                return true
            default:
                return false
            }
        }
    }
    
    private enum TimerConfig {
        static let tickInterval: Duration = .seconds(0.1)
    }
    
    // Dependencies
    private let settingsStore: SettingsStore
    private let notificationService: NotificationService
    
    // Forward settings properties for convenience
    var focusDuration: TimeInterval {
        get { settingsStore.focusDuration }
        set { settingsStore.focusDuration = newValue }
    }
    
    var settingsMinutes: Int {
        get { settingsStore.settingsMinutes }
        set { settingsStore.settingsMinutes = newValue }
    }
    
    var settingsSeconds: Int {
        get { settingsStore.settingsSeconds }
        set { settingsStore.settingsSeconds = newValue }
    }
    
    // Timer state
    var timeLeft: TimeInterval
    var status: TimerStatus = .stopped
    var progress: Double = 1.0
    
    // Notification auth state exposed for UI
    var notificationStatus: NotificationStatus = .unknown
    
    private var endTime: Date?
    private var timerTask: Task<Void, Never>?
    private var sessionDuration: TimeInterval = 0 // Duration at start of current session
    
    init(settingsStore: SettingsStore? = nil, notificationService: NotificationService? = nil) {
        self.settingsStore = settingsStore ?? SettingsStore()
        let service = notificationService ?? NotificationService()
        self.notificationService = service
        self.timeLeft = self.settingsStore.focusDuration
        self.sessionDuration = self.settingsStore.focusDuration
        self.progress = 1.0
        
        service.onAuthorizationChange = { [weak self] granted, error in
            guard let self = self else { return }
            if let error {
                self.notificationStatus = .error(error.localizedDescription)
            } else {
                self.notificationStatus = granted ? .granted : .denied
            }
        }
        
        self.notificationService.requestPermission()
        setupLifecycleObserver()
        setupSettingsObserver()
    }
    
    private func setupSettingsObserver() {
        // Observe changes to focusDuration and update timer if stopped
        withObservationTracking {
            _ = settingsStore.focusDuration
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if self.status == .stopped {
                    self.timeLeft = self.settingsStore.focusDuration
                    self.sessionDuration = self.settingsStore.focusDuration
                    self.progress = 1.0
                }
                self.setupSettingsObserver() // Re-register observer
            }
        }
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
    
    @objc private func appWillTerminate() {
        print("App is quitting - Cancelling pending notifications.")
        notificationService.cancelPendingNotifications()
    }
    
    // MARK: - Timer Actions
    
    func start() {
        guard status != .running else { return }
        
        if timeLeft <= 0 && status == .stopped {
            timeLeft = focusDuration
        }
        
        // Capture the duration for this session
        if status == .stopped {
            sessionDuration = focusDuration
        }
        
        if sessionDuration == 0 {
            return
        }
        
        status = .running
        endTime = Date().addingTimeInterval(timeLeft)
        
        toggleIdleTimer(true)
        notificationService.scheduleCompletion(after: timeLeft)
        
        // Start structured-concurrency ticking task
        timerTask?.cancel()
        timerTask = Task {
            // Loop at a fixed tick interval to keep UI responsive without wasting battery
            while !Task.isCancelled {
                try? await Task.sleep(for: TimerConfig.tickInterval)
                
                // Jump back to Main Actor to update UI
                await MainActor.run {
                    self.tick()
                }
            }
        }
    }
    
    func pause() {
        status = .paused
        timerTask?.cancel()
        timerTask = nil
        notificationService.cancelPendingNotifications()
        endTime = nil
        toggleIdleTimer(false)
    }
    
    func reset() {
        internalStop(shouldCancelNotification: true)
        timeLeft = focusDuration
        sessionDuration = focusDuration
        progress = 1.0
    }
    
    func stop() {
        internalStop(shouldCancelNotification: true)
    }
    
    private func internalStop(shouldCancelNotification: Bool) {
        status = .stopped
        timerTask?.cancel()
        timerTask = nil
        endTime = nil
        toggleIdleTimer(false)
        
        if shouldCancelNotification {
            notificationService.cancelPendingNotifications()
        }
    }
    
    // MARK: - Screen Wake Logic (iOS Only)
    private func toggleIdleTimer(_ on: Bool) {
        #if os(iOS)
        // isIdleTimerDisabled = true means "Don't sleep"
        UIApplication.shared.isIdleTimerDisabled = on
        #endif
    }
    
    private func tick() {
        guard let endTime = endTime else { return }
        
        let remaining = endTime.timeIntervalSinceNow
        
        if remaining > 0 {
            timeLeft = remaining
            progress = timeLeft / sessionDuration
        } else {
            // Timer finished - don't cancel notification so it can deliver
            internalStop(shouldCancelNotification: false)
            timeLeft = focusDuration
            progress = 1.0
        }
    }
    
    // MARK: - Formatters
    
    var minutesString: String {
        String(format: "%02d", Int(timeLeft) / 60)
    }
    
    var secondsString: String {
        String(format: "%02d", Int(timeLeft) % 60)
    }
    
    var timeString: String {
        minutesString + ":" + secondsString
    }
    
    var secondsRingProgress: Double {
        let seconds = timeLeft.truncatingRemainder(dividingBy: 60)
        return (seconds == 0 && status != .stopped) ? 0.0 : seconds / 60.0
    }
}
