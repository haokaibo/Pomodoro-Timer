//
//  PomodoroView.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI
#if os(macOS)
import AppKit
#endif

struct PomodoroView: View {
    @Environment(TimerManager.self) var manager
    var closeAction: (() -> Void)?
    
    private enum AnimationConfig {
        static let fastSecondsThreshold: Double = 0.98
        static let fastSecondsDuration: Double = 0.5
        static let slowSecondsDuration: Double = 1.0
    }
    
    @State private var isHovering = false
    @State private var showSettings = false
    
    var showControls: Bool {
        PlatformConfig.isIOS ? true : isHovering
    }
    
    private var secondsAnimation: Animation? {
        let isAlmostFullSecond = manager.secondsRingProgress > AnimationConfig.fastSecondsThreshold
        let duration = isAlmostFullSecond ? AnimationConfig.fastSecondsDuration : AnimationConfig.slowSecondsDuration
        return .linear(duration: duration)
    }

    var body: some View {
        GeometryReader { geo in
            let isLandscape = PlatformConfig.isIOS ? (geo.size.width > geo.size.height) : false
            
            // Dynamic Layouts
            let mainLayout = isLandscape ? AnyLayout(HStackLayout(spacing: 50)) : AnyLayout(VStackLayout(spacing: 20))
            let controlsLayout = isLandscape ? AnyLayout(VStackLayout(spacing: 30)) : AnyLayout(HStackLayout(spacing: 25))
        
            ZStack(alignment: .topTrailing) {
                // BACKGROUND
                if PlatformConfig.isMacOS {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.black.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1))
                } else {
                    Color.black.ignoresSafeArea()
                }
                
                // DRAG HANDLE (Mac only): sits above the background, below the controls,
                // so dragging empty areas moves the floating panel.
                #if os(macOS)
                WindowDragArea()
                #endif
                // MAIN CONTENT
                mainLayout {
                    
                    // --- RINGS COMPONENT ---
                    ZStack {
                        // Outer Ring (Seconds)
                        CircularProgressView(
                            progress: manager.secondsRingProgress,
                            color: .neonCyan,
                            lineWidth: 3,
                            showBackgroundTrack: true,
                            animation: secondsAnimation
                        )
                        .padding(5) // Reduced padding so outer ring is closer to edge
                        
                        // Inner Ring (Progress)
                        CircularProgressView(
                            progress: manager.progress,
                            color: .neonCyan,
                            lineWidth: 9, // Slightly thicker for visibility
                            animation: .linear(duration: 1.0)
                        )
                        .padding(18)
                        
                        // Text Display
                        VStack(spacing: 0) {
                            Text(manager.minutesString)
                                .font(.system(size: UIConfig.TimerView.minuteFontSize, weight: .medium, design: .rounded))
                                .foregroundColor(.white)
                                .monospacedDigit()
                                .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            
                            Text(manager.secondsString)
                                .font(.system(size: UIConfig.TimerView.secondFontSize, weight: .medium, design: .rounded))
                                .foregroundColor(.neonCyan)
                                .monospacedDigit()
                                .padding(.top, -2)
                        }
                        .offset(y: -2)
                    }
                    .frame(
                        width: UIConfig.TimerView.ringSize,
                        height: UIConfig.TimerView.ringSize
                    )
                    
                    // --- CONTROLS COMPONENT ---
                    controlsLayout {
                        
                        MiniControlIcon(icon: "arrow.counterclockwise") { manager.reset() }
                        
                        MiniControlIcon(
                            icon: manager.status == .running ? "pause.fill" : "play.fill",
                            isPrimary: true
                        ) {
                            if manager.status == .running { manager.pause() }
                            else { manager.start() }
                        }
                        
                        // Settings Button
                        if PlatformConfig.isIOS {
                            MiniControlIcon(icon: "gearshape.fill") {
                                showSettings = true
                            }
                        } else {
                            #if os(macOS)
                            MacSettingsControl()
                            #endif
                        }
                    }
                    // On Mac, we need a bit of padding at bottom so buttons don't touch the edge
                    .padding(.bottom, isLandscape ? 0 : 15)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // CLOSE BUTTON (Mac Only)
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
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) { self.isHovering = hovering }
        }
        .frame(width: UIConfig.TimerView.containerSize?.width, height: UIConfig.TimerView.containerSize?.height)
.sheet(isPresented: $showSettings) {
            if PlatformConfig.isIOS {
                NavigationStack {
                    SettingsView()
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") { showSettings = false }
                            }
                        }
                }
                .environment(manager)
                .preferredColorScheme(.dark)
            }
        }
        .alert(
            "Notifications Disabled",
            isPresented: Binding(
                get: { manager.notificationStatus == .denied },
                set: { newValue in
                    if !newValue && manager.notificationStatus == .denied {
                        manager.notificationStatus = .unknown
                    }
                }
            )
        ) {
            Button("OK") {
                manager.notificationStatus = .unknown
            }
        } message: {
            Text("To get alerts when a focus session ends, enable notifications for Pomodoro Timer in Settings.")
        }
    }
}

#if os(macOS)
private struct MacSettingsControl: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button(action: openSettingsWindow) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: UIConfig.ControlButton.secondarySize, height: UIConfig.ControlButton.secondarySize)

                Image(systemName: "gearshape.fill")
                    .font(.system(size: UIConfig.ControlButton.secondaryIconFont, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
    }

    private func openSettingsWindow() {
        NSApp.activate(ignoringOtherApps: true)
        openSettings()
        NSApp.activate(ignoringOtherApps: true)
    }
}
#endif

// Helper: Control Button
struct MiniControlIcon: View {
    let icon: String
    var isPrimary: Bool = false
    let action: () -> Void
    
    private var size: CGFloat {
        isPrimary ? UIConfig.ControlButton.primarySize : UIConfig.ControlButton.secondarySize
    }
    
    private var iconFont: CGFloat {
        isPrimary ? UIConfig.ControlButton.primaryIconFont : UIConfig.ControlButton.secondaryIconFont
    }
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(isPrimary ? Color.neonCyan : Color.white.opacity(0.1))
                    .frame(width: size, height: size)
                    .shadow(color: isPrimary ? .neonCyan.opacity(0.4) : .clear, radius: 4)
                
                Image(systemName: icon)
                    .font(.system(size: iconFont, weight: .bold))
                    .foregroundColor(isPrimary ? .black : .white)
            }
        }
        .buttonStyle(.plain)
    }
}

// Preview
struct PomodoroView_Previews: PreviewProvider {
    static var previews: some View {
        PomodoroView(closeAction: {})
            .environment(TimerManager())
    }
}
