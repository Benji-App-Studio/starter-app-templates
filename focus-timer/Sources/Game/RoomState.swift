import Foundation

/// Everything the game remembers, saved as one JSON value.
struct RoomState: Codable, Equatable {
    var petName = StoryConfig.defaultName
    var cookies = 0
    var pies = 0
    var ownedItems: Set<String> = []
    /// Item id per slot.
    var placed: [RoomSlot: String] = [:]
    var skin = Catalog.defaultSkin.id
    var ownedSkins: Set<String> = [Catalog.defaultSkin.id]
    var sounds = true
    /// Leaving the app during a session burns the batch. Off by default.
    var strict = false
    var screenAlwaysOn = false
    var alerts = false
    var focusMinutes = Economy.defaultFocus
    var breakMinutes = Economy.defaultBreak
}
