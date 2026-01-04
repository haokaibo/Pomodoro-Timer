//
//  TimerManager.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI
import Combine

class TimerManager: ObservableObject {

    // Shared defaults
    @AppStorage("focusDuration") var focusDuration: Int = 1500
    
    // Live data
    @Published var timeRemaining: Int = 1500
    @Published var isRunning: Bool = false
    @Published var startTime: Date?
    
    private var timer: AnyCancellable?
    
    init() {
        // TODO:
        // We manually read UserDefaults to set the initial state correctly
        // let savedValue = UserDefaults.standard.integer(forKey: "focusDuration")
        
        // Initialize with saved duration
        timeRemaining = focusDuration
    }
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        startTime = Date()
        // Create the timer publisher
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func stop() {
        isRunning = false
        timer?.cancel()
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
            // Call your notification function here
        }
    }
    
    // Helper to format string "25:00"
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

