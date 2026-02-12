import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let hotKeyManager = HotKeyManager()
    private let viewModel = QueryViewModel()
    private var panel: FloatingPanel?
    private var localEventMonitor: Any?
    private var globalEventMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = ProductIcon.appImage()

        buildPanelIfNeeded()
        hotKeyManager.registerOptionSpace()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(togglePanel),
            name: .toggleQueryPanel,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(hidePanel),
            name: .dismissQueryPanel,
            object: nil
        )

        installDismissEventMonitors()
    }

    @objc private func togglePanel() {
        buildPanelIfNeeded()
        guard let panel else { return }

        if panel.isVisible && NSApp.isActive && panel.isKeyWindow {
            panel.orderOut(nil)
            return
        }

        NSApp.activate(ignoringOtherApps: true)
        panel.center()
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(panel.contentView)
        NotificationCenter.default.post(name: .focusQueryInput, object: nil)
    }

    @objc private func hidePanel() {
        panel?.orderOut(nil)
    }

    private func buildPanelIfNeeded() {
        guard panel == nil else { return }

        let contentView = QueryPanelView(viewModel: viewModel)
        let hosting = NSHostingView(rootView: contentView)

        let panel = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 620, height: 360),
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = true
        panel.animationBehavior = .utilityWindow
        panel.contentView = hosting

        self.panel = panel
    }

    private func installDismissEventMonitors() {
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self, let panel = self.panel, panel.isVisible else {
                return event
            }

            if event.type == .keyDown, event.keyCode == 53 {
                panel.orderOut(nil)
                return nil
            }

            if event.type == .leftMouseDown || event.type == .rightMouseDown {
                if !panel.frame.contains(NSEvent.mouseLocation) {
                    panel.orderOut(nil)
                }
            }
            return event
        }

        globalEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            guard let self, let panel = self.panel, panel.isVisible else { return }
            if !panel.frame.contains(NSEvent.mouseLocation) {
                panel.orderOut(nil)
            }
        }
    }
}
