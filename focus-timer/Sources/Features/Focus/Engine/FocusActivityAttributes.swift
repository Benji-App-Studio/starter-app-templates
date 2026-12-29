import ActivityKit
import Foundation

/// What the Lock Screen and Dynamic Island timer shows. Shared by the app and the widget extension.
nonisolated struct FocusActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var isBreak: Bool
        var startedAt: Date
        var endsAt: Date
        /// Seconds to go when the clock is held by a pause.
        var heldAt: TimeInterval?
        /// The oven stays on past the end, so the clock counts up from there.
        var keepsBaking: Bool
        var tag: String?
        /// The pet's look, for its picture.
        var look: String
    }

    let petName: String
}
