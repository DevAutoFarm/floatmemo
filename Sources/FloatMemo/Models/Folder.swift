import Foundation

struct Folder: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String = "Untitled"
    var color: String = MemoColor.gray.rawValue
    var sortOrder: Int = 0
    var createdAt: Date = Date()
}
