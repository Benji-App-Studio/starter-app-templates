import Foundation

nonisolated enum AvatarAccessory: String, Codable, CaseIterable, Identifiable, Sendable {
    case none, crown, partyHat, bowTie, headphones

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "None"
        case .crown: "Crown"
        case .partyHat: "Party hat"
        case .bowTie: "Bow tie"
        case .headphones: "Headphones"
        }
    }

    var art: Art? {
        switch self {
        case .none: nil
        case .crown: .accCrown
        case .partyHat: .accPartyhat
        case .bowTie: .accBowtie
        case .headphones: .accHeadphones
        }
    }

    /// Party hat, bow tie and headphones are Premium; the crown is free and earns a trophy.
    var isPremium: Bool { self == .partyHat || self == .bowTie || self == .headphones }

    /// Where it sits on the avatar: hats on top, the bow tie below the face.
    var sitsOnTop: Bool { self != .bowTie }
}
