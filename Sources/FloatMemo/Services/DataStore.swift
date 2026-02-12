import Foundation
import os.log

@MainActor
@Observable
class DataStore {
    private(set) var memos: [Memo] = []
    private(set) var folders: [Folder] = []
    private let storageDirectory: URL
    private let logger = Logger(subsystem: "io.github.floatmemo.FloatMemo", category: "DataStore")

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        storageDirectory = appSupport.appendingPathComponent("FloatMemo", isDirectory: true)
        try? FileManager.default.createDirectory(at: storageDirectory, withIntermediateDirectories: true)
        load()
    }

    // For testing
    init(storageDirectory: URL) {
        self.storageDirectory = storageDirectory
        try? FileManager.default.createDirectory(at: storageDirectory, withIntermediateDirectories: true)
        load()
    }

    // MARK: - Memo CRUD

    func addMemo(_ memo: Memo) {
        memos.append(memo)
    }

    @discardableResult
    func createMemo() -> Memo {
        var memo = Memo()
        memo.positionX = Double.random(in: 100...500)
        memo.positionY = Double.random(in: 100...500)
        memos.append(memo)
        return memo
    }

    func updateMemo(_ memo: Memo) {
        if let index = memos.firstIndex(where: { $0.id == memo.id }) {
            memos[index] = memo
        }
    }

    func deleteMemo(id: UUID) {
        memos.removeAll { $0.id == id }
    }

    func memo(withID id: UUID) -> Memo? {
        memos.first { $0.id == id }
    }

    // MARK: - Folder CRUD

    func addFolder(_ folder: Folder) {
        folders.append(folder)
    }

    func updateFolder(_ folder: Folder) {
        if let index = folders.firstIndex(where: { $0.id == folder.id }) {
            folders[index] = folder
        }
    }

    func deleteFolder(id: UUID) {
        // Nullify folder reference in memos (mimics .nullify delete rule)
        for i in memos.indices where memos[i].folderID == id {
            memos[i].folderID = nil
        }
        folders.removeAll { $0.id == id }
    }

    // MARK: - Persistence

    func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        do {
            let memoData = try encoder.encode(memos)
            try memoData.write(to: memosFileURL, options: .atomic)
        } catch {
            logger.error("Failed to save memos: \(error.localizedDescription)")
        }

        do {
            let folderData = try encoder.encode(folders)
            try folderData.write(to: foldersFileURL, options: .atomic)
        } catch {
            logger.error("Failed to save folders: \(error.localizedDescription)")
        }
    }

    func load() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        if let data = try? Data(contentsOf: memosFileURL),
           let loaded = try? decoder.decode([Memo].self, from: data) {
            memos = loaded
        }

        if let data = try? Data(contentsOf: foldersFileURL),
           let loaded = try? decoder.decode([Folder].self, from: data) {
            folders = loaded
        }
    }

    // MARK: - Private

    private var memosFileURL: URL {
        storageDirectory.appendingPathComponent("memos.json")
    }

    private var foldersFileURL: URL {
        storageDirectory.appendingPathComponent("folders.json")
    }
}
