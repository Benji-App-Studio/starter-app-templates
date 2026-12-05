import Foundation

/// A set of themes the feed rotates through, one per card. Premium.
struct ThemeMix: Identifiable, Hashable {
    let id: String
    let name: String
    let themeIDs: [String]

    var themes: [CardTheme] { themeIDs.compactMap { ThemeCatalog.theme(id: $0) } }
    var cover: CardTheme { themes.first ?? ThemeCatalog.fallback }
}
