import Foundation

/// What can sit on the Home shelf: a journal or the Workbooks tile at the end.
enum ShelfItem: Hashable, Identifiable {
    case journal(UUID)
    case workbooks

    var id: String {
        switch self {
        case .journal(let id): id.uuidString
        case .workbooks: "workbooks"
        }
    }
}
