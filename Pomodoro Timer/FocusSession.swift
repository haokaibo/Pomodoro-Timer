//
//  FocusSession.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import Foundation
import SwiftData

@Model
class FocusSession {
    var startTime: Date
    var duration: Int // Duration in seconds
    var tag: String   // e.g., "Work", "Study"

    init(startTime: Date, duration: Int, tag: String) {
        self.startTime = startTime
        self.duration = duration
        self.tag = tag
    }
}
