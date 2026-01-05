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
    
    private enum Constants {
        static let defaultAnimationDuration: Double = 1.0
        static let backgroundOpacity: Double = 0.2
        static let minVisibleProgress: Double = 0.001
        static let glowOpacity: Double = 0.5
        static let glowRadius: CGFloat = 5
    }
    
    // Smooth animation for ring updates
    var animation: Animation? = .linear(duration: Constants.defaultAnimationDuration)
    
    var body: some View {
        ZStack {
            if showBackgroundTrack {
                Circle()
                    .stroke(color.opacity(Constants.backgroundOpacity), lineWidth: lineWidth)
            }
            
            Circle()
                // Start from top (minus 90 degrees)
                .rotation(.degrees(-90))
                .trim(from: 0, to: CGFloat(max(progress, Constants.minVisibleProgress))) // Ensure tiny sliver exists to prevent visual glitches at 0
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                // Apply smooth animation to the trim value change
                .animation(animation, value: progress)
                // Subtle glow effect
                .shadow(color: color.opacity(Constants.glowOpacity), radius: Constants.glowRadius, x: 0, y: 0)
        }
    }
}
