//
//  CircularProgressView.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI

struct CircularProgressView: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat
    var showBackgroundTrack: Bool = false
    
    // Smooth animation for ring updates
    var animation: Animation? = .linear(duration: 1.0)
    
    var body: some View {
        ZStack {
            if showBackgroundTrack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: lineWidth)
            }
            
            Circle()
                // Start from top (minus 90 degrees)
                .rotation(.degrees(-90))
                .trim(from: 0, to: CGFloat(max(progress, 0.001))) // Ensure tiny sliver exists to prevent visual glitches at 0
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                // Apply smooth animation to the trim value change
                .animation(animation, value: progress)
                // Subtle glow effect
                .shadow(color: color.opacity(0.5), radius: 5, x: 0, y: 0)
        }
    }
}
