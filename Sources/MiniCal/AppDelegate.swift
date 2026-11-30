import AppKit
import SwiftUI

// MenuBarExtra only handles the left click, so the right click is caught here
// and turned into a small menu under the status item.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var rightClickMonitor: Any?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        rightClickMonitor = NSEvent.addLocalMonitorForEvents(matching: .rightMouseDown) { [weak self] event in
            guard let self, let window = event.window, window.className.contains("StatusBarWindow") else {
                return event
            }
            self.showMenu(under: window)
            return nil
        }
        // Opening a moment after launch goes through the same path as the right-click menu.
        Task { await EventStore.shared.requestAccessIfNeeded() }
        if CommandLine.arguments.contains("--settings") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                self?.openSettings()
            }
        }
    }

    private func showMenu(under window: NSWindow) {
        guard let view = window.contentView else { return }
        let menu = NSMenu()
        let settingsItem = menu.addItem(withTitle: String(localized: "Settings…"), action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(.separator())
        let quitItem = menu.addItem(withTitle: String(localized: "Quit MiniCal"), action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        let bottom = view.isFlipped ? view.bounds.maxY + 5 : view.bounds.minY - 5
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: bottom), in: view)
    }

    @objc func openSettings() {
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView())
            controller.sizingOptions = [.minSize]
            let window = NSWindow(contentViewController: controller)
            window.title = String(localized: "MiniCal Settings")
            window.styleMask = [.titled, .closable, .resizable]
            window.isReleasedWhenClosed = false
            settingsWindow = window
        }
        guard let window = settingsWindow else { return }
        if !window.isVisible {
            fit(window)
        }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        // SwiftUI may still adjust the size once the window is on screen, so place it again then.
        DispatchQueue.main.async { [weak self] in
            self?.fit(window)
        }
    }

    // Sizes the window to fit the screen under the mouse and centers it there.
    private func fit(_ window: NSWindow) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? window.screen ?? NSScreen.main
        guard let visible = screen?.visibleFrame else { return }
        let content = NSRect(x: 0, y: 0, width: 880, height: 640)
        var frame = window.frameRect(forContentRect: content)
        frame.size.height = min(frame.height, visible.height - 40)
        frame.size.width = min(frame.width, visible.width - 40)
        frame.origin.x = visible.midX - frame.width / 2
        frame.origin.y = visible.midY - frame.height / 2
        window.setFrame(frame, display: true)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
