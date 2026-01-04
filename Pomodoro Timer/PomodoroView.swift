//
//  PomodoroView.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI

// Match the specific Cyan color from your original image reference
extension Color {
    static let neonCyan = Color(red: 0.44, green: 1.0, blue: 0.91) // ~ #6fffe9
    static let darkBg = Color(red: 0.11, green: 0.11, blue: 0.12)  // Apple Dark Grey
}



import SwiftUI

struct PomodoroView: View {
    // 1. Receive the manager injected by the Controller
    @EnvironmentObject var manager: TimerManager
    
    // 2. Receive the close action from the Controller
    var closeAction: (() -> Void)?
    
    // State to handle hover effects for a cleaner "widget" look
    @State private var isHovering = false
    
    // Responsive sizing
    #if os(iOS)
    // iPhone sizes (Larger)
    private let ringSize: CGFloat = 280
    private let minuteFontSize: CGFloat = 80
    private let secondFontSize: CGFloat = 24
    private let containerSize: CGSize? = nil // Full screen
    #else
    // Mac sizes (Widget)
    private let ringSize: CGFloat = 110
    private let minuteFontSize: CGFloat = 38
    private let secondFontSize: CGFloat = 14
    private let containerSize: CGSize? = CGSize(width: 220, height: 180)
    #endif
    
    // Check if controls should be visible
    var showControls: Bool {
        #if os(iOS)
        return true // Always show on iPhone
        #else
        return isHovering // Only show on Hover on Mac
        #endif
    }
    
    // Animation logic for the seconds ring (Smooth tick, instant reset)
    private var secondsAnimation: Animation? {
        return manager.secondsRingProgress > 0.98 ? .none : .linear(duration: 1.0)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // BACKGROUND
            #if os(macOS)
            // We add a subtle background here because the NSPanel is clear
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            #else
            // iOS Full Screen Background
            Color.black.ignoresSafeArea()
            #endif
            
            // MAIN CONTENT
            VStack(spacing: 12) {
                
                // TIMER RINGS & TEXT
                ZStack {
                    // Outer Ring (Seconds)
                    CircularProgressView(
                        progress: manager.secondsRingProgress,
                        color: .neonCyan,
                        lineWidth: 3,
                        showBackgroundTrack: true,
                        animation: .linear(duration: 1.0)
                    )
                    .padding(6)
                    
                    // Inner Ring (Progress)
                    CircularProgressView(
                        progress: manager.progress,
                        color: .neonCyan,
                        lineWidth: 8,
                        animation: .linear(duration: 1.0)
                    )
                    .padding(18)
                    
                    // Text
                    VStack(spacing: -2) {
                        Text(manager.minutesString)
                            .font(.system(size: minuteFontSize, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .monospacedDigit()
                            .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                        
                        Text(manager.secondsString)
                            .font(.system(size: secondFontSize, weight: .medium, design: .rounded))
                            .foregroundColor(.neonCyan)
                            .monospacedDigit()
                    }
                    .offset(y: -4)
                }
                .frame(width: ringSize, height: ringSize)
                .padding(.top, 15) // Push down slightly from top edge
                
                // CONTROLS
                // Only visible when hovering to keep widget clean
                HStack(spacing: 20) {
                    // Reset
                    MiniControlIcon(icon: "arrow.counterclockwise") {
                        manager.reset()
                    }
//                    .opacity(isHovering ? 1 : 0)
//                    .disabled(!isHovering)
                    
                    // Play/Pause (Always visible, but emphasized on hover)
                    MiniControlIcon(
                        icon: manager.status == .running ? "pause.fill" : "play.fill",
                        isPrimary: true
                    ) {
                        if manager.status == .running { manager.pause() }
                        else { manager.start() }
                    }
                }
                .padding(.bottom, 10)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // CLOSE BUTTON (Top Right)
            // Only visible on hover
            if let action = closeAction {
                Button(action: action) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
                .padding(10)
                .opacity(showControls ? 1 : 0)
            }
        }
        // Mouse Tracking
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                self.isHovering = hovering
            }
        }
        .frame(width: containerSize?.width, height: containerSize?.height) // Meet the device size requirement
    }
}

// Helper: Smaller Control Buttons for the Widget
struct MiniControlIcon: View {
    let icon: String
    var isPrimary: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(isPrimary ? Color.neonCyan : Color.white.opacity(0.1))
                    .frame(width: isPrimary ? 32 : 26, height: isPrimary ? 32 : 26)
                    .shadow(color: isPrimary ? .neonCyan.opacity(0.4) : .clear, radius: 4)
                
                Image(systemName: icon)
                    .font(.system(size: isPrimary ? 14 : 12, weight: .bold))
                    .foregroundColor(isPrimary ? .black : .white)
            }
        }
        .buttonStyle(.plain)
    }
}

// --- PREVIEW ---
// This allows you to see the view in Xcode Canvas
struct PomodoroView_Previews: PreviewProvider {
    static var previews: some View {
        PomodoroView(closeAction: {})
            .environmentObject(TimerManager())
    }
}
