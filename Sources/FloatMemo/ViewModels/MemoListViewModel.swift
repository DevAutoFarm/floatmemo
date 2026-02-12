import SwiftUI

@MainActor
@Observable
class MemoListViewModel {
    private let dataStore: DataStore
    private let windowManager: WindowManager

    var searchText: String = ""
    var selectedFolderID: UUID?

    var memos: [Memo] { dataStore.memos }

    var folders: [Folder] {
        dataStore.folders.sorted { $0.sortOrder < $1.sortOrder }
    }

    var unfiledMemoCount: Int {
        memos.filter { $0.folderID == nil }.count
    }

    var filteredMemos: [Memo] {
        var result = memos

        // Filter by folder
        if let selectedFolderID = selectedFolderID {
            result = result.filter { $0.folderID == selectedFolderID }
        }

        // Filter by search text
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.content.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Sort by updatedAt descending
        return result.sorted { $0.updatedAt > $1.updatedAt }
    }

    init(dataStore: DataStore, windowManager: WindowManager) {
        self.dataStore = dataStore
        self.windowManager = windowManager
    }

    func createNewMemo() {
        windowManager.createNewMemo()
    }

    func deleteMemo(_ memo: Memo) {
        windowManager.deleteMemo(memo.id)
    }

    func openMemo(_ memo: Memo) {
        windowManager.openMemo(memo)
    }

    func showAll() {
        windowManager.showAll()
    }

    func hideAll() {
        windowManager.closeAll()
    }

    // MARK: - Folder Management

    func createFolder(name: String) {
        let folder = Folder(name: name, sortOrder: folders.count)
        dataStore.addFolder(folder)
        dataStore.save()
    }

    func deleteFolder(_ folder: Folder) {
        dataStore.deleteFolder(id: folder.id)
        dataStore.save()
        if selectedFolderID == folder.id {
            selectedFolderID = nil
        }
    }

    func renameFolder(_ folder: Folder, to name: String) {
        var updated = folder
        updated.name = name
        dataStore.updateFolder(updated)
        dataStore.save()
    }

    func assignMemoToFolder(_ memo: Memo, folderID: UUID?) {
        var updated = memo
        updated.folderID = folderID
        dataStore.updateMemo(updated)
        dataStore.save()
    }

    func memoCount(for folderID: UUID?) -> Int {
        if let folderID = folderID {
            return memos.filter { $0.folderID == folderID }.count
        }
        return memos.count
    }
}
