import Foundation

nonisolated enum AvatarCharacter: String, Codable, CaseIterable, Identifiable, Sendable {
    case drop, leaf, moon, peach, pebble, flower

    var id: String { rawValue }

    var art: Art {
        switch self {
        case .drop: .avatarDrop
        case .leaf: .avatarLeaf
        case .moon: .avatarMoon
        case .peach: .avatarPeach
        case .pebble: .avatarPebble
        case .flower: .avatarFlower
        }
    }

    var title: String { rawValue.capitalized }
}
