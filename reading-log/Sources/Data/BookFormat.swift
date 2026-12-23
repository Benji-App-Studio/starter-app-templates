import Foundation

nonisolated enum BookFormat: String, CaseIterable, Identifiable, Codable, Sendable {
    case physical, ebook, audiobook

    var id: String { rawValue }

    var title: String {
        switch self {
        case .physical: "Physical"
        case .ebook: "E-Book"
        case .audiobook: "Audiobook"
        }
    }

    var symbol: String {
        switch self {
        case .physical: "book.closed"
        case .ebook: "ipad"
        case .audiobook: "headphones"
        }
    }
}
