import Foundation

/// Which Posy sits on the Today header, or none. The reference calls these pets.
enum Buddy: String, CaseIterable, Identifiable, Sendable {
    case wave, cozy, reader, sweetheart, none

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wave: "Hello Posy"
        case .cozy: "Cozy Posy"
        case .reader: "Bookish Posy"
        case .sweetheart: "Sweet Posy"
        case .none: "No buddy"
        }
    }

    var pose: MascotPose? {
        switch self {
        case .wave: .welcome
        case .cozy: .cozy
        case .reader: .read
        case .sweetheart: .heart
        case .none: nil
        }
    }
}
