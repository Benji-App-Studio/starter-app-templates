import Foundation

/// Where a book sits in the library. Each status is also a shelf.
nonisolated enum BookStatus: String, CaseIterable, Identifiable, Codable, Sendable {
    case toRead, reading, finished, abandoned

    var id: String { rawValue }

    var title: String {
        switch self {
        case .toRead: "To Read"
        case .reading: "Reading"
        case .finished: "Finished"
        case .abandoned: "Did Not Finish"
        }
    }

    var symbol: String {
        switch self {
        case .toRead: "bookmark"
        case .reading: "book"
        case .finished: "checkmark.seal.fill"
        case .abandoned: "xmark.circle"
        }
    }
}
