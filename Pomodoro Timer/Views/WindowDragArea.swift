//
//  WindowDragArea.swift
//  Pomodoro Timer
//
//  An explicit, transparent drag handle for the floating macOS panel.
//  Relying on `NSWindow.isMovableByWindowBackground` alone is fragile with
//  NSHostingView (SwiftUI content can swallow the mouse-down), so we start the
//  window drag ourselves.
//
#if os(macOS)
import SwiftUI
import AppKit

struct WindowDragArea: NSViewRepresentable {
    func makeNSView(context: Context) -> DragView { DragView() }
    func updateNSView(_ nsView: DragView, context: Context) {}

    final class DragView: NSView {
        override var mouseDownCanMoveWindow: Bool { true }
        override var acceptsFirstResponder: Bool { false }

        // The panel is non-activating and may not be key yet:
        // let the very first click start a drag instead of being eaten.
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
    }
}
#endif
