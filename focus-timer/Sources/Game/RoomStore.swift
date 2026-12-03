import Foundation
import Observation

/// The pet, the wallet and the room. Persisted in UserDefaults on every change.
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

    func owns(_ item: DecorItem) -> Bool { state.ownedItems.contains(item.id) }
    func owns(_ skin: Skin) -> Bool { state.ownedSkins.contains(skin.id) }

    func item(in slot: RoomSlot) -> DecorItem? {
        state.placed[slot].flatMap(Catalog.item)
    }

    func earn(_ reward: Reward) {
        state.cookies += reward.cookies
        state.pies += reward.pies
    }

    /// Spends the price and places the item. False when the wallet is short.
    @discardableResult
    func buy(_ item: DecorItem) -> Bool {
        guard !owns(item) else {
            place(item)
            return true
        }
        guard spend(item.price) else { return false }
        state.ownedItems.insert(item.id)
        place(item)
        return true
    }

    func place(_ item: DecorItem) {
        state.placed[item.slot] = item.id
    }

    func clear(_ slot: RoomSlot) {
        state.placed[slot] = nil
    }

    @discardableResult
    func buy(_ skin: Skin) -> Bool {
        guard let price = skin.price, !owns(skin) else { return true }
        guard spend(price) else { return false }
        state.ownedSkins.insert(skin.id)
        return true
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
