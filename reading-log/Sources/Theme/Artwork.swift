import SwiftUI

/// Spot illustrations from Sume, in the same gouache style as Quill (see the README). Each one is
/// a transparent PNG, so it sits on paper, on a card or on the dark looks alike.
nonisolated enum Artwork: String, CaseIterable, Sendable {
    case featureBooks = "art-feature-books"
    case featureStats = "art-feature-stats"
    case featureSummary = "art-feature-summary"
    case featureLooks = "art-feature-looks"
    case featureSessions = "art-feature-sessions"
    case featureShelves = "art-feature-shelves"
    case streak = "art-streak"
    case star = "art-star"
    case welcomeScene = "art-welcome-scene"
    case quillShelf = "quill-shelf"
}

extension Image {
    /// The illustration's image. Labelled `art:` so it never clashes with the asset symbols Xcode
    /// generates. It is decorative, so VoiceOver never reads the file name; callers size it.
    init(art artwork: Artwork) {
        self.init(decorative: artwork.rawValue)
    }
}
