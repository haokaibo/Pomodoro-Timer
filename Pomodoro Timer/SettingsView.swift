//
//  SettingView.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI

struct SettingsView: View {
    // "focusDuration" is the unique key.
    // If no value is saved yet, it defaults to 1500 (25 mins).
    @AppStorage("focusDuration") var focusDuration: Int = 1500
    
    var body: some View {
        Form {
            Picker("Focus Duration", selection: $focusDuration) {
                Text("15 Minutes").tag(900)
                Text("25 Minutes").tag(1500)
                Text("30 Minutes").tag(1800)
                Text("45 Minutes").tag(2700)
                Text("60 Minutes").tag(3600)
            }
            .pickerStyle(.menu) // Looks like a standard dropdown
            
            Text("Changes apply on the next reset.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 200) // Keep the settings window small
    }
}
