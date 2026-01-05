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
    private let focusDurationKey = "focusDuration"
    private let defaultDuration: TimeInterval = 1500 // 25 minutes
    
    var focusDuration: TimeInterval {
        didSet {
            UserDefaults.standard.set(focusDuration, forKey: focusDurationKey)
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
    
    init() {
        let savedValue = UserDefaults.standard.double(forKey: focusDurationKey)
        self.focusDuration = savedValue > 0 ? savedValue : defaultDuration
        print("[SettingsStore] Loaded duration: \(self.focusDuration)")
    }
}
