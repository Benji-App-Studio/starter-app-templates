import Foundation

nonisolated struct AvatarStyle: Codable, Equatable, Sendable {
    var character: AvatarCharacter = .drop
    var background: AvatarBackground = .sky
    var accessory: AvatarAccessory = .none
}
