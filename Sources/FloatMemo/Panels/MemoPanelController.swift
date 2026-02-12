import AppKit
import SwiftUI

@MainActor
class MemoPanelController: NSWindowController, NSWindowDelegate {
    let memoID: UUID
    let viewModel: MemoViewModel
    var onClose: ((UUID) -> Void)?

    init(memo: Memo, dataStore: DataStore, autoSaveManager: AutoSaveManager) {
        self.memoID = memo.id
        self.viewModel = MemoViewModel(memo: memo, dataStore: dataStore, autoSaveManager: autoSaveManager)

        let panel = MemoPanel(contentRect: NSRect(
            x: memo.positionX, y: memo.positionY,
            width: memo.width, height: memo.height
        ))
        super.init(window: panel)

        let hostingView = PanelHostingView(rootView: MemoView(viewModel: viewModel))
        panel.contentView = hostingView
        panel.delegate = self

        NotificationCenter.default.addObserver(
            self, selector: #selector(windowDidMove(_:)),
            name: NSWindow.didMoveNotification, object: panel
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(windowDidResize(_:)),
            name: NSWindow.didResizeNotification, object: panel
        )
    }

    required init?(coder: NSCoder) { fatalError("Not supported") }

    @objc func windowDidMove(_ notification: Notification) {
        guard let window = self.window else { return }
        viewModel.memo.positionX = window.frame.origin.x
        viewModel.memo.positionY = window.frame.origin.y
        viewModel.memo.updatedAt = Date()
        viewModel.markDirty()
    }

    @objc func windowDidResize(_ notification: Notification) {
        guard let window = self.window else { return }
        viewModel.memo.width = window.frame.width
        viewModel.memo.height = window.frame.height
        viewModel.memo.updatedAt = Date()
        viewModel.markDirty()
    }

    func updateSpaceBehavior(_ behavior: SpaceBehavior) {
        window?.collectionBehavior = behavior.collectionBehavior
    }

    func windowWillClose(_ notification: Notification) {
        onClose?(memoID)
    }
}
