import Observation
import SwiftUI

/// The feed's persisted choices: topic, theme, icon, muted words, reminders and the one-time
/// first-session flags. Screens read and write `state`; every change is saved at once.
@Observable
final class FeedSettings {
    var state: FeedState { didSet { if state != oldValue { save() } } }

    private let defaults: UserDefaults
    private static let key = "feed.state"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        state = defaults.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode(FeedState.self, from: $0) } ?? FeedState()
    }

    var themeChoice: ThemeChoice {
        ThemeChoice(rawValue: state.themeChoice) ?? .theme(ThemeCatalog.defaultID)
    }

    func choose(_ choice: ThemeChoice) {
        state.themeChoice = choice.rawValue
        var recent = state.recentThemes.filter { $0 != choice.rawValue }
        recent.insert(choice.rawValue, at: 0)
        state.recentThemes = Array(recent.prefix(9))
    }

    /// The title on the feed's topic pill.
    var selectionTitle: String {
        switch state.selection {
        case FeedSelection.general: "General"
        case FeedSelection.favorites: "My favorites"
        case FeedSelection.own: "My own"
        case FeedSelection.mix: "My mix"
        default: LibraryCategory.with(id: state.selection)?.title ?? "General"
        }
    }

    func isMuted(_ text: String) -> Bool {
        let lowered = text.lowercased()
        return state.mutedWords.contains { lowered.contains($0.lowercased()) }
    }

    /// Back to defaults. Used by "Delete all data" and "Reset app".
    func reset() {
        state = FeedState()
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(state), forKey: Self.key)
    }
}
