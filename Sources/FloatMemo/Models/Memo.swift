import Foundation

struct Memo: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var title: String = ""
    var content: String = ""
    var color: String = MemoColor.yellow.rawValue
    var positionX: Double = 100.0
    var positionY: Double = 100.0
    var width: Double = 300.0
    var height: Double = 400.0
    var screenID: String = ""
    var isPinned: Bool = false
    var isCompact: Bool = false
    var opacity: Double = 0.95
    var fontSize: Int = 14
    var spaceBehavior: String = SpaceBehavior.allSpaces.rawValue
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var folderID: UUID? = nil  // replaces @Relationship folder: Folder?

    var memoColor: MemoColor { MemoColor(rawValue: color) ?? .yellow }
    var displayTitle: String {
        title.isEmpty ? String(content.prefix(30)) + (content.count > 30 ? "..." : "") : title
    }
}
