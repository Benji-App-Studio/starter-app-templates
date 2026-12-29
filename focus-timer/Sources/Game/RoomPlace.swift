import Foundation

/// The places the pet can live in. Every place has the same slots, and any piece fits in any place.
enum RoomPlace: String, CaseIterable, Codable, Identifiable {
    case bakery, garden

    var id: String { rawValue }

    var name: String {
        switch self {
        case .bakery: "BAKERY"
        case .garden: "GARDEN TERRACE"
        }
    }

    var art: String {
        switch self {
        case .bakery: "room"
        case .garden: "room-garden"
        }
    }

    /// Nil for the first room, which is there from the start.
    var price: Price? {
        switch self {
        case .bakery: nil
        case .garden: .cookies(300)
        }
    }

    var next: RoomPlace? { neighbour(1) }
    var previous: RoomPlace? { neighbour(-1) }

    private func neighbour(_ step: Int) -> RoomPlace? {
        guard let index = Self.allCases.firstIndex(of: self), Self.allCases.indices.contains(index + step) else { return nil }
        return Self.allCases[index + step]
    }
}
