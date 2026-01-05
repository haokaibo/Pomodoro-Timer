//
//  SettingsStore.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-05.
//

import Foundation
import Observation

/// Manages persistent app settings using UserDefaults
@Observable
class SettingsStore {
    private enum Defaults {
        static let focusDuration: TimeInterval = 25 * 60 // 25 minutes
    }
    
    private let focusDurationKey = "focusDuration"
    
    var focusDuration: TimeInterval {
        didSet {
            UserDefaults.standard.set(focusDuration, forKey: focusDurationKey)
        }
    }
    
    var settingsMinutes: Int {
        get {
            Int(focusDuration) / 60
        }
        set {
            let minutes = max(0, newValue)
            let seconds = Int(focusDuration) % 60
            focusDuration = TimeInterval(minutes * 60 + seconds)
        }
    }
    
    var settingsSeconds: Int {
        get {
            Int(focusDuration) % 60
        }
        set {
            let clampedSeconds = max(0, min(newValue, 59))
            let minutes = Int(focusDuration) / 60
            focusDuration = TimeInterval(minutes * 60 + clampedSeconds)
        }
    }
    
    init() {
        let savedValue = UserDefaults.standard.double(forKey: focusDurationKey)
        if savedValue.isNaN || savedValue <= 0 {
            self.focusDuration = Defaults.focusDuration
            print("[SettingsStore] Using default focus duration due to invalid stored value: \(savedValue)")
        } else {
            self.focusDuration = savedValue
            print("[SettingsStore] Loaded duration: \(self.focusDuration)")
        }
    }
}
