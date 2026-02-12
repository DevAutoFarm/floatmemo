import AppKit
import SwiftUI

@MainActor
@Observable
class WindowManager {
    private(set) var panels: [UUID: MemoPanelController] = [:]
    private let dataStore: DataStore
    private(set) var allMemosVisible: Bool = true
    let autoSaveManager: AutoSaveManager
    private(set) var displayTracker: DisplayTracker?

    init(dataStore: DataStore) {
        self.dataStore = dataStore
        self.autoSaveManager = AutoSaveManager(dataStore: dataStore)
        self.displayTracker = DisplayTracker(windowManager: self)
    }

    func openMemo(_ memo: Memo) {
        guard panels[memo.id] == nil else {
            panels[memo.id]?.showWindow(nil)
            panels[memo.id]?.window?.orderFront(nil)
            return
        }
        let controller = MemoPanelController(memo: memo, dataStore: dataStore, autoSaveManager: autoSaveManager)
        controller.onClose = { [weak self] id in
            self?.panels.removeValue(forKey: id)
        }
        panels[memo.id] = controller

        // Verify memo position is on a valid screen
        let memoPoint = NSPoint(x: memo.positionX, y: memo.positionY)
        let isOnScreen = NSScreen.screens.contains { NSMouseInRect(memoPoint, $0.frame, false) }
        if !isOnScreen, let primary = NSScreen.main {
            controller.window?.setFrameOrigin(NSPoint(
                x: primary.visibleFrame.origin.x + Double.random(in: 50...200),
                y: primary.visibleFrame.origin.y + Double.random(in: 50...200)
            ))
        }

        controller.showWindow(nil)
    }

    func closeMemo(_ memoID: UUID) {
        panels[memoID]?.close()
        panels.removeValue(forKey: memoID)
    }

    func closeAll() {
        panels.values.forEach { $0.close() }
        panels.removeAll()
        allMemosVisible = false
    }

    func showAll() {
        for (_, controller) in panels {
            controller.showWindow(nil)
            controller.window?.orderFront(nil)
        }
        allMemosVisible = true
    }

    func toggleAllMemos() {
        if allMemosVisible {
            for (_, controller) in panels {
                controller.window?.orderOut(nil)
            }
            allMemosVisible = false
        } else {
            showAll()
        }
    }

    @discardableResult
    func createNewMemo() -> Memo {
        var memo = dataStore.createMemo()

        // Set screen to the screen where the mouse cursor currently is
        let mouseLocation = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouseLocation, $0.frame, false) }
        memo.screenID = screen?.stableIdentifier ?? NSScreen.primaryIdentifier

        // Set position within the current screen's visible frame
        if let visibleFrame = screen?.visibleFrame {
            memo.positionX = visibleFrame.origin.x + Double.random(in: 50...max(51, visibleFrame.width - 350))
            memo.positionY = visibleFrame.origin.y + Double.random(in: 50...max(51, visibleFrame.height - 450))
        }

        dataStore.updateMemo(memo)
        dataStore.save()
        openMemo(memo)
        return memo
    }

    func restoreAllMemos() {
        for memo in dataStore.memos {
            openMemo(memo)
        }
    }

    func deleteMemo(_ memoID: UUID) {
        closeMemo(memoID)
        dataStore.deleteMemo(id: memoID)
        dataStore.save()
    }
}
