import Foundation

/// The full-screen pages over the room.
enum RoomPage: String, Identifiable {
    case shop, book

    var id: String { rawValue }
}
