import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct MemoListView: View {
    @Bindable var viewModel: MemoListViewModel
    @State private var showingNewFolderAlert = false
    @State private var newFolderName = ""

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("FloatMemo")
                    .font(.headline)
                Spacer()
                Button {
                    viewModel.createNewMemo()
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.plain)
                .keyboardShortcut("n", modifiers: .command)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            // Search
            TextField("Search...", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)

            // Main content with folder sidebar
            HStack(spacing: 0) {
                // Folder sidebar
                VStack(alignment: .leading, spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 2) {
                            // All Memos
                            FolderRow(
                                name: "All",
                                count: viewModel.memos.count,
                                isSelected: viewModel.selectedFolderID == nil
                            )
                            .onTapGesture {
                                viewModel.selectedFolderID = nil
                            }

                            // Unfiled
                            FolderRow(
                                name: "Unfiled",
                                count: viewModel.unfiledMemoCount,
                                isSelected: false
                            )
                            .onTapGesture {
                                viewModel.selectedFolderID = nil
                                viewModel.searchText = ""
                            }

                            Divider()
                                .padding(.vertical, 4)

                            // User folders
                            ForEach(viewModel.folders) { folder in
                                FolderRow(
                                    name: folder.name,
                                    count: viewModel.memoCount(for: folder.id),
                                    isSelected: viewModel.selectedFolderID == folder.id
                                )
                                .onTapGesture {
                                    viewModel.selectedFolderID = folder.id
                                }
                                .contextMenu {
                                    Button("Rename") {
                                        renameFolderPrompt(folder)
                                    }
                                    Button("Delete", role: .destructive) {
                                        viewModel.deleteFolder(folder)
                                    }
                                }
                                .onDrop(of: [.text], delegate: FolderDropDelegate(
                                    folderID: folder.id,
                                    viewModel: viewModel
                                ))
                            }
                        }
                        .padding(4)
                    }

                    // New Folder button
                    Button {
                        showingNewFolderAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle")
                                .font(.system(size: 10))
                            Text("Folder")
                                .font(.system(size: 10))
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .foregroundStyle(.secondary)
                }
                .frame(width: 100)

                Divider()

                // Memo list
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(viewModel.filteredMemos, id: \.id) { memo in
                            MemoListRow(memo: memo)
                                .onTapGesture { viewModel.openMemo(memo) }
                                .contextMenu {
                                    Menu("Move to Folder") {
                                        Button("Remove from Folder") {
                                            viewModel.assignMemoToFolder(memo, folderID: nil)
                                        }
                                        .disabled(memo.folderID == nil)

                                        Divider()

                                        ForEach(viewModel.folders) { folder in
                                            Button(folder.name) {
                                                viewModel.assignMemoToFolder(memo, folderID: folder.id)
                                            }
                                            .disabled(memo.folderID == folder.id)
                                        }
                                    }

                                    Divider()

                                    Button("Delete", role: .destructive) {
                                        viewModel.deleteMemo(memo)
                                    }
                                }
                                .onDrag {
                                    NSItemProvider(object: memo.id.uuidString as NSString)
                                }
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }

            Divider()

            // Footer
            HStack {
                Button("Show All") { viewModel.showAll() }
                    .buttonStyle(.plain)
                    .font(.caption)
                Spacer()
                Button("Hide All") { viewModel.hideAll() }
                    .buttonStyle(.plain)
                    .font(.caption)
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .frame(width: 400, height: 450)
        .alert("New Folder", isPresented: $showingNewFolderAlert) {
            TextField("Folder Name", text: $newFolderName)
            Button("Cancel", role: .cancel) {
                newFolderName = ""
            }
            Button("Create") {
                if !newFolderName.isEmpty {
                    viewModel.createFolder(name: newFolderName)
                    newFolderName = ""
                }
            }
        }
    }

    private func renameFolderPrompt(_ folder: Folder) {
        let alert = NSAlert()
        alert.messageText = "Rename Folder"
        alert.informativeText = "Enter a new name for '\(folder.name)':"
        alert.addButton(withTitle: "Rename")
        alert.addButton(withTitle: "Cancel")

        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        textField.stringValue = folder.name
        alert.accessoryView = textField

        if alert.runModal() == .alertFirstButtonReturn {
            let newName = textField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !newName.isEmpty {
                viewModel.renameFolder(folder, to: newName)
            }
        }
    }
}

struct FolderRow: View {
    let name: String
    let count: Int
    let isSelected: Bool

    var body: some View {
        HStack {
            Text(name)
                .font(.system(size: 11))
                .lineLimit(1)
            Spacer()
            Text("\(count)")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
        )
        .contentShape(Rectangle())
    }
}

struct FolderDropDelegate: DropDelegate {
    let folderID: UUID
    let viewModel: MemoListViewModel

    func performDrop(info: DropInfo) -> Bool {
        guard let itemProvider = info.itemProviders(for: [.text]).first else {
            return false
        }

        itemProvider.loadItem(forTypeIdentifier: UTType.text.identifier, options: nil) { data, error in
            if let data = data as? Data,
               let uuidString = String(data: data, encoding: .utf8),
               let memoID = UUID(uuidString: uuidString) {
                DispatchQueue.main.async {
                    if let memo = viewModel.memos.first(where: { $0.id == memoID }) {
                        viewModel.assignMemoToFolder(memo, folderID: folderID)
                    }
                }
            }
        }

        return true
    }
}

struct MemoListRow: View {
    let memo: Memo
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(memo.memoColor.tintColor(for: colorScheme))
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 2) {
                Text(memo.displayTitle)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)

                Text(memo.updatedAt, style: .relative)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if memo.isPinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(.orange)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(.quaternary.opacity(0.5)))
    }
}
