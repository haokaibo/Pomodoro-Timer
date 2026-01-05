//
//  FloatingTimerController.swift
//  Pomodoro Timer
//
//  Created by Kaibo Hao on 2026-01-03.
//
#if os(macOS)
import SwiftUI
import AppKit

class FloatingTimerController {
    var window: NSPanel?
    // 1. New property to store the callback
    var onWindowClosed: (() -> Void)?
    
    private var timerManager: TimerManager
    
    init(timerManager: TimerManager, onWindowClosed: @escaping () -> Void) {
            self.timerManager = timerManager
            self.onWindowClosed = onWindowClosed
            setupWindow()
        }
    
    private func setupWindow() {
        // Create the window (NSPanel is better for widgets)
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 220, height: 180),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        
        // VISUALS: Make it transparent and floating
        panel.isRestorable = false
        panel.isFloatingPanel = true
        panel.level = .floating // IMPORTANT: Keeps it always on top
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true // Allows dragging by clicking anywhere
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        
        // Set the SwiftUI content
        // We pass the "closeAction" here to hide the window
        let contentView = PomodoroView(closeAction: { [weak self] in
            self?.hide()
            self?.onWindowClosed?()
        }).environmentObject(timerManager)
        
        panel.contentView = NSHostingView(rootView: contentView)
        
        // Center it on screen initially
        panel.center()
        
        self.window = panel
    }
    
    func show() {
        window?.makeKeyAndOrderFront(nil)
    }
    
    func hide() {
        window?.orderOut(nil)
    }
    
    func toggle() {
        if window?.isVisible == true {
            hide()
        } else {
            show()
        }
    }
}

#endif
