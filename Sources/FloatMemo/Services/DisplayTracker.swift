import AppKit
import os.log

@MainActor
@Observable
class DisplayTracker {
    private let logger = Logger(subsystem: "io.github.floatmemo.FloatMemo", category: "DisplayTracker")

    /// Maps memo IDs to their original screen identifiers and positions (for restore after reconnect)
    private var displaysBeforeChange: [UUID: (screenID: String, position: NSPoint)] = [:]

    private weak var windowManager: WindowManager?

    init(windowManager: WindowManager) {
        self.windowManager = windowManager
        observeDisplayChanges()
    }

    private func observeDisplayChanges() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleDisplayChange()
            }
        }
    }

    private func handleDisplayChange() {
        guard let windowManager = windowManager else { return }
        let currentScreenIDs = Set(NSScreen.screens.map { $0.stableIdentifier })

        for (memoID, controller) in windowManager.panels {
            guard let window = controller.window else { continue }
            let currentScreenID = window.screen?.stableIdentifier ?? NSScreen.primaryIdentifier

            // Check if the memo's screen still exists
            if !currentScreenIDs.contains(currentScreenID) {
                // Display disconnected - save original position and move to primary
                displaysBeforeChange[memoID] = (screenID: controller.viewModel.memo.screenID, position: window.frame.origin)

                if let primary = NSScreen.main {
                    let newOrigin = NSPoint(
                        x: primary.visibleFrame.origin.x + 50,
                        y: primary.visibleFrame.origin.y + 50
                    )
                    window.setFrameOrigin(newOrigin)
                    controller.viewModel.memo.screenID = primary.stableIdentifier
                    controller.viewModel.markDirty()
                }
                logger.info("Moved memo \(memoID) to primary display (original display disconnected)")
            }
        }

        // Check if any previously-disconnected displays reconnected
        for (memoID, saved) in displaysBeforeChange {
            if currentScreenIDs.contains(saved.screenID),
               let controller = windowManager.panels[memoID] {
                // Restore to original display and position
                controller.window?.setFrameOrigin(saved.position)
                controller.viewModel.memo.screenID = saved.screenID
                controller.viewModel.markDirty()
                displaysBeforeChange.removeValue(forKey: memoID)
                logger.info("Restored memo \(memoID) to reconnected display \(saved.screenID)")
            }
        }
    }
}
