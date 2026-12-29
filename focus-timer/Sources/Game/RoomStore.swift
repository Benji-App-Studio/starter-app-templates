import Foundation
import Observation

/// The pet, the wallet and the rooms. Persisted in UserDefaults on every change.
@Observable
final class RoomStore {
    var state: RoomState {
        didSet { save() }
    }

    @ObservationIgnored private let defaults: UserDefaults
    private static let key = "room.state"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(RoomState.self, from: data) {
            state = saved
        } else {
            state = RoomState()
        }
    }

    var petName: String { state.petName }
    var skin: Skin { Catalog.skin(state.skin) }

    func balance(_ currency: Currency) -> Int {
        currency == .cookies ? state.cookies : state.pies
    }

    func canAfford(_ price: Price) -> Bool {
        balance(price.currency) >= price.amount
    }

    func owns(_ ware: Ware) -> Bool {
        switch ware {
        case .item(let item): state.ownedItems.contains(item.id)
        case .skin(let skin): state.ownedSkins.contains(skin.id)
        case .place(let place): state.ownedPlaces.contains(place)
        }
    }

    func item(in slot: RoomSlot, of place: RoomPlace) -> DecorItem? {
        state.rooms[place]?[slot].flatMap(Catalog.item)
    }

    /// The furniture of a room.
    func items(in place: RoomPlace) -> [DecorItem] {
        RoomSlot.allCases.compactMap { item(in: $0, of: place) }
    }

    func earn(_ reward: Reward) {
        state.cookies += reward.cookies
        state.pies += reward.pies
    }

    /// Spends the price and puts the piece in its place, the look on the pet, or the pet in the
    /// room. False when the wallet is short.
    func buy(_ ware: Ware) -> Bool {
        if !owns(ware), let price = ware.price {
            guard spend(price) else { return false }
        }
        switch ware {
        case .item(let item):
            state.ownedItems.insert(item.id)
            put(item, in: state.place)
        case .skin(let skin):
            state.ownedSkins.insert(skin.id)
            state.skin = skin.id
        case .place(let place):
            state.ownedPlaces.insert(place)
            state.place = place
        }
        return true
    }

    func put(_ item: DecorItem, in place: RoomPlace) {
        state.rooms[place, default: [:]][item.slot] = item.id
    }

    func clear(_ slot: RoomSlot, in place: RoomPlace) {
        state.rooms[place]?[slot] = nil
    }

    /// Adds a tag and returns it as saved. Nil when the name is empty, taken, or the list is full.
    func addTag(_ name: String) -> String? {
        let tag = String(name.trimmingCharacters(in: .whitespacesAndNewlines).uppercased().prefix(TagConfig.nameLimit))
        guard !tag.isEmpty, !state.tags.contains(tag), state.tags.count < TagConfig.limit else { return nil }
        state.tags.append(tag)
        return tag
    }

    /// Takes a tag off the list. Past sessions keep it.
    func removeTag(_ tag: String) {
        state.tags.removeAll { $0 == tag }
        if state.tag == tag { state.tag = nil }
    }

    func rename(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        state.petName = trimmed.isEmpty ? StoryConfig.defaultName : String(trimmed.prefix(StoryConfig.nameLimit)).uppercased()
    }

    /// Back to a new pet and an empty room. Used by Delete data and Reset app.
    func reset() {
        state = RoomState()
    }

    private func spend(_ price: Price) -> Bool {
        guard canAfford(price) else { return false }
        switch price.currency {
        case .cookies: state.cookies -= price.amount
        case .pies: state.pies -= price.amount
        }
        return true
    }

    private func save() {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: Self.key)
        }
    }
}
