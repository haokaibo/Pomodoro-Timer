//
//  PomodoroView.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//

import SwiftUI

extension Color {
    static let neonCyan = Color(red: 0.44, green: 1.0, blue: 0.91)
    static let darkBg = Color(red: 0.11, green: 0.11, blue: 0.12)
}

struct PomodoroView: View {
    @EnvironmentObject var manager: TimerManager
    var closeAction: (() -> Void)?
    
    @State private var isHovering = false
    @State private var showSettings = false
    
    // --- 1. OPTIMIZED SIZES ---
    #if os(iOS)
    private let ringSize: CGFloat = 280
    private let minuteFontSize: CGFloat = 80
    private let secondFontSize: CGFloat = 24
    private let containerSize: CGSize? = nil
    #else
    // macOS Widget Sizes (Fixed for Readability)
    private let ringSize: CGFloat = 130 // Increased to fill space better
    private let minuteFontSize: CGFloat = 48 // Larger, bolder text
    private let secondFontSize: CGFloat = 16 // More legible seconds
    private let containerSize: CGSize? = CGSize(width: 200, height: 220)
    #endif
    
    var showControls: Bool {
        #if os(iOS)
        return true
        #else
        return isHovering
        #endif
    }
    
    private var secondsAnimation: Animation? {
        return manager.secondsRingProgress > 0.98 ? .linear(duration: 0.1) : .linear(duration: 1.0)
    }

    var body: some View {
        GeometryReader { geo in
            // --- 2. FIX LAYOUT LOGIC ---
            // On iOS: Detect rotation.
            // On macOS: Always force "False" (Portrait) so we stack vertically.
            // This prevents the ring from trying to be 220px wide and clipping.
            #if os(iOS)
            let isLandscape = geo.size.width > geo.size.height
            #else
            let isLandscape = false
            #endif
            
            // Dynamic Layouts
            let mainLayout = isLandscape ? AnyLayout(HStackLayout(spacing: 50)) : AnyLayout(VStackLayout(spacing: 20))
            let controlsLayout = isLandscape ? AnyLayout(VStackLayout(spacing: 30)) : AnyLayout(HStackLayout(spacing: 25))
        
            ZStack(alignment: .topTrailing) {
                // BACKGROUND
                #if os(macOS)
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black.opacity(0.85))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
                #else
                Color.black.ignoresSafeArea()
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
                        VStack(spacing: 0) { // Tighter spacing
                            Text(manager.minutesString)
                                .font(.system(size: minuteFontSize, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .monospacedDigit()
                                .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            
                            Text(manager.secondsString)
                                .font(.system(size: secondFontSize, weight: .medium, design: .rounded))
                                .foregroundColor(.neonCyan)
                                .monospacedDigit()
                                .padding(.top, -2) // Pull seconds up slightly
                        }
                        .offset(y: -2)
                    }
                    // --- 3. FIX FRAME SIZE ---
                    .frame(
                        width: ringSize,
                        height: ringSize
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
                        // --- SETTINGS BUTTON (FIXED) ---
                        #if os(iOS)
                        // iOS: Use Button with Sheet
                        MiniControlIcon(icon: "gearshape.fill") {
                            showSettings = true
                        }
                        #elseif os(macOS)
                        // macOS: Use SettingsLink (The only valid way to open Settings in modern SwiftUI)
                        SettingsLink {
                            // We manually replicate the MiniControlIcon look here
                            // so it matches the other buttons perfectly.
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.1))
                                    .frame(width: 26, height: 26) // Same size as MiniControlIcon
                                
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 12, weight: .bold)) // Same font as MiniControlIcon
                                    .foregroundColor(.white)
                            }
                        }
                        .buttonStyle(.plain) // Removes standard link styling (blue text/underline)
                        #endif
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
        .frame(width: containerSize?.width, height: containerSize?.height)
        #if os(iOS)
        // SETTINGS SHEET
        .sheet(isPresented: $showSettings) {
           NavigationStack {
               SettingsView()
                   .toolbar {
                       ToolbarItem(placement: .confirmationAction) {
                           Button("Done") { showSettings = false }
                       }
                   }
           }
           .environmentObject(manager)
           .preferredColorScheme(.dark)
       }
       #endif
    }
}
// Helper: Control Button
struct MiniControlIcon: View {
    let icon: String
    var isPrimary: Bool = false
    let action: () -> Void
    
    // Logic to determine size based on OS
    #if os(iOS)
    // iPhone Sizes (Touch Friendly)
    // Primary (Play): 72pt | Secondary: 50pt
    private var size: CGFloat { isPrimary ? 72 : 50 }
    private var iconFont: CGFloat { isPrimary ? 32 : 20 }
    #else
    // macOS Sizes (Mouse Friendly - Original)
    // Primary (Play): 32pt | Secondary: 26pt
    private var size: CGFloat { isPrimary ? 32 : 26 }
    private var iconFont: CGFloat { isPrimary ? 14 : 12 }
    #endif
    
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
            .environmentObject(TimerManager())
    }
}
