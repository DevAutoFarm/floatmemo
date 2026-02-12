import SwiftUI

@MainActor
@Observable
class MemoViewModel {
    private let dataStore: DataStore
    private let autoSaveManager: AutoSaveManager
    var memo: Memo  // struct copy - mutable

    var isPreviewMode: Bool = false
    var isDirty: Bool = false

    var folderName: String? {
        guard let folderID = memo.folderID else { return nil }
        return dataStore.folders.first { $0.id == folderID }?.name
    }

    var content: String {
        get { memo.content }
        set {
            memo.content = newValue
            memo.updatedAt = Date()
            isDirty = true
            syncAndSave()
        }
    }

    var title: String {
        get { memo.title }
        set {
            memo.title = newValue
            memo.updatedAt = Date()
            isDirty = true
            syncAndSave()
        }
    }

    init(memo: Memo, dataStore: DataStore, autoSaveManager: AutoSaveManager) {
        self.memo = memo
        self.dataStore = dataStore
        self.autoSaveManager = autoSaveManager
    }

    func markDirty() {
        syncToDataStore()
        autoSaveManager.markDirty()
    }

    func save() {
        syncToDataStore()
        autoSaveManager.saveImmediately()
        isDirty = false
    }

    func togglePreview() {
        isPreviewMode.toggle()
    }

    func setColor(_ color: MemoColor) {
        memo.color = color.rawValue
        memo.updatedAt = Date()
        syncAndSave()
    }

    func setOpacity(_ opacity: Double) {
        memo.opacity = opacity
        memo.updatedAt = Date()
        syncAndSave()
    }

    func togglePin() {
        memo.isPinned.toggle()
        memo.updatedAt = Date()
        syncAndSave()
    }

    func toggleCompact() {
        memo.isCompact.toggle()
        memo.updatedAt = Date()
        syncAndSave()
    }

    private func syncToDataStore() {
        dataStore.updateMemo(memo)
    }

    private func syncAndSave() {
        syncToDataStore()
        autoSaveManager.markDirty()
    }
}
