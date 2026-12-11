import Foundation

/// A named film stock. The names are invented; none is a real film or brand.
nonisolated struct FilmPreset: Identifiable, Sendable, Hashable {
    let id: String
    let name: String
    /// One short line for the Films tab.
    let note: String
    let isPro: Bool
    let look: FilmLook
}
