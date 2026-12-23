import Foundation

nonisolated enum LibrarySort: String, CaseIterable, Identifiable, Codable, Sendable {
    case added, started, finished, title, author

    var id: String { rawValue }

    var title: String {
        switch self {
        case .added: "By add date"
        case .started: "By start date"
        case .finished: "By finish date"
        case .title: "By book name"
        case .author: "By author name"
        }
    }

    /// The two orders a sort offers, first one first.
    var orderTitles: (forward: String, reverse: String) {
        switch self {
        case .added, .started, .finished: ("Newest first", "Oldest first")
        case .title, .author: ("A-Z", "Z-A")
        }
    }
}
