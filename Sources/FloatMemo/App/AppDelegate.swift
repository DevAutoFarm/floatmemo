import AppKit

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    var hotkeyManager: HotkeyManager?
    private weak var windowManager: WindowManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let showInDock = UserDefaults.standard.bool(forKey: "showInDock")
        NSApp.setActivationPolicy(showInDock ? .regular : .accessory)
    }

    func setupHotkeyManager(windowManager: WindowManager) {
        self.windowManager = windowManager
        hotkeyManager = HotkeyManager(windowManager: windowManager)
        setupNotificationObservers()
    }

    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: .createNewMemo,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.windowManager?.createNewMemo()
            }
        }

        NotificationCenter.default.addObserver(
            forName: .toggleAllMemos,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.windowManager?.toggleAllMemos()
            }
        }
    }

    func setDockIconVisible(_ visible: Bool) {
        NSApp.setActivationPolicy(visible ? .regular : .accessory)
        UserDefaults.standard.set(visible, forKey: "showInDock")
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        return true
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
