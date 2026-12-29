import Foundation

/// Everything the game remembers, saved as one JSON value. A new field needs a default here and a
/// line in `init(from:)`, so a save from an older version keeps its wallet and its rooms.
struct RoomState: Codable, Equatable {
    var petName = StoryConfig.defaultName
    var cookies = 0
    var pies = 0
    var ownedItems: Set<String> = []
    var ownedPlaces: Set<RoomPlace> = [.bakery]
    /// The room on show.
    var place = RoomPlace.bakery
    /// Item id per slot, for each room.
    var rooms: [RoomPlace: [RoomSlot: String]] = [:]
    var skin = Catalog.defaultSkin.id
    var ownedSkins: Set<String> = [Catalog.defaultSkin.id]
    /// The present in a new bakery has been opened.
    var gifted = false
    var sounds = true
    var ambience = Ambience.off
    var ambienceVolume = 0.6
    /// Leaving the app during a session burns the batch. Off by default.
    var strict = false
    /// The oven stays on past the end until the batch is taken out.
    var keepBaking = false
    var screenAlwaysOn = false
    var alerts = false
    var focusMinutes = Economy.defaultFocus
    var breakMinutes = Economy.defaultBreak
    /// What people focus on, in their own words.
    var tags = TagConfig.starters
    var tag: String?
}

extension RoomState {
    init(from decoder: any Decoder) throws {
        self.init()
        let box = try decoder.container(keyedBy: CodingKeys.self)
        petName = try box.decodeIfPresent(String.self, forKey: .petName) ?? petName
        cookies = try box.decodeIfPresent(Int.self, forKey: .cookies) ?? cookies
        pies = try box.decodeIfPresent(Int.self, forKey: .pies) ?? pies
        ownedItems = try box.decodeIfPresent(Set<String>.self, forKey: .ownedItems) ?? ownedItems
        ownedPlaces = try box.decodeIfPresent(Set<RoomPlace>.self, forKey: .ownedPlaces) ?? ownedPlaces
        place = try box.decodeIfPresent(RoomPlace.self, forKey: .place) ?? place
        // Version 1.0.0 had one room, saved under `placed`.
        let first = try decoder.container(keyedBy: FirstVersionKeys.self).decodeIfPresent([RoomSlot: String].self, forKey: .placed)
        rooms = try box.decodeIfPresent([RoomPlace: [RoomSlot: String]].self, forKey: .rooms) ?? [.bakery: first ?? [:]]
        skin = try box.decodeIfPresent(String.self, forKey: .skin) ?? skin
        ownedSkins = try box.decodeIfPresent(Set<String>.self, forKey: .ownedSkins) ?? ownedSkins
        // A save without the field is a bakery that is already open.
        gifted = try box.decodeIfPresent(Bool.self, forKey: .gifted) ?? true
        sounds = try box.decodeIfPresent(Bool.self, forKey: .sounds) ?? sounds
        ambience = try box.decodeIfPresent(Ambience.self, forKey: .ambience) ?? ambience
        ambienceVolume = try box.decodeIfPresent(Double.self, forKey: .ambienceVolume) ?? ambienceVolume
        strict = try box.decodeIfPresent(Bool.self, forKey: .strict) ?? strict
        keepBaking = try box.decodeIfPresent(Bool.self, forKey: .keepBaking) ?? keepBaking
        screenAlwaysOn = try box.decodeIfPresent(Bool.self, forKey: .screenAlwaysOn) ?? screenAlwaysOn
        alerts = try box.decodeIfPresent(Bool.self, forKey: .alerts) ?? alerts
        focusMinutes = try box.decodeIfPresent(Int.self, forKey: .focusMinutes) ?? focusMinutes
        breakMinutes = try box.decodeIfPresent(Int.self, forKey: .breakMinutes) ?? breakMinutes
        tags = try box.decodeIfPresent([String].self, forKey: .tags) ?? tags
        tag = try box.decodeIfPresent(String.self, forKey: .tag)
    }

    private enum FirstVersionKeys: CodingKey {
        case placed
    }
}
