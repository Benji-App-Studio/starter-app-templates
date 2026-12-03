import Observation
import SwiftUI

/// The small persisted state the root view routes on. The game lives in `RoomStore`, sessions in
/// SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case story, room
    }

    var storyDone: Bool { didSet { defaults.set(storyDone, forKey: Keys.storyDone) } }
    /// Last known Pro entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }

    var stage: Stage { storyDone ? .room : .story }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        storyDone = defaults.bool(forKey: Keys.storyDone)
        entitled = defaults.bool(forKey: Keys.entitled)
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        entitled = false
        storyDone = false
    }

    private enum Keys {
        static let storyDone = "app.storyDone"
        static let entitled = "app.entitled"
    }
}
