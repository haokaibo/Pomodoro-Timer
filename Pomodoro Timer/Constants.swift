//
//  Constants.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-05.
//

import SwiftUI

// MARK: - Colors
extension Color {
    /// Primary neon color used throughout the app (Glowing Mint/Cyan)
    static let neonCyan = Color(red: 0.44, green: 1.0, blue: 0.91)
    
    /// Dark background color for iOS
    static let darkBg = Color(red: 0.11, green: 0.11, blue: 0.12)
}

// MARK: - Platform Configuration
enum PlatformConfig {
    #if os(iOS)
    static let isIOS = true
    static let isMacOS = false
    #else
    static let isIOS = false
    static let isMacOS = true
    #endif
}

// MARK: - UI Configuration
enum UIConfig {
    // Timer View Sizes
    enum TimerView {
        #if os(iOS)
        static let ringSize: CGFloat = 280
        static let minuteFontSize: CGFloat = 80
        static let secondFontSize: CGFloat = 24
        static let containerSize: CGSize? = nil
        #else
        static let ringSize: CGFloat = 130
        static let minuteFontSize: CGFloat = 48
        static let secondFontSize: CGFloat = 16
        static let containerSize: CGSize? = CGSize(width: 200, height: 220)
        #endif
    }
    
    // Control Button Sizes
    enum ControlButton {
        #if os(iOS)
        static let primarySize: CGFloat = 72
        static let secondarySize: CGFloat = 50
        static let primaryIconFont: CGFloat = 32
        static let secondaryIconFont: CGFloat = 20
        #else
        static let primarySize: CGFloat = 32
        static let secondarySize: CGFloat = 26
        static let primaryIconFont: CGFloat = 14
        static let secondaryIconFont: CGFloat = 12
        #endif
    }
    
    // Settings View
    enum SettingsView {
        static let width: CGFloat = 350
        static let height: CGFloat = 320
    }
}

// MARK: - View Extensions
extension View {
    /// Conditionally applies a modifier to a view
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
