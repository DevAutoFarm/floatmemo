import AppKit

enum SpaceBehavior: String, CaseIterable, Codable {
    case allSpaces
    case followUser
    case stayOnSpace

    var collectionBehavior: NSWindow.CollectionBehavior {
        switch self {
        case .allSpaces: return [.canJoinAllSpaces, .fullScreenAuxiliary]
        case .followUser: return [.moveToActiveSpace, .fullScreenAuxiliary]
        case .stayOnSpace: return [.fullScreenAuxiliary]
        }
    }
}
