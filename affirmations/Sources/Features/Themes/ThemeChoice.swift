import Foundation

/// What the feed is dressed in: one built-in theme, a rotating mix, or a theme the person made.
enum ThemeChoice: Hashable {
    case theme(String)
    case mix(String)
    case custom(String)

    init?(rawValue: String) {
        let parts = rawValue.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return nil }
        switch parts[0] {
        case "theme": self = .theme(parts[1])
        case "mix": self = .mix(parts[1])
        case "custom": self = .custom(parts[1])
        default: return nil
        }
    }

    var rawValue: String {
        switch self {
        case .theme(let id): "theme:\(id)"
        case .mix(let id): "mix:\(id)"
        case .custom(let id): "custom:\(id)"
        }
    }

    /// The theme for the card at `index`. A mix walks through its themes; the others never change.
    func theme(at index: Int, custom: [CustomTheme]) -> CardTheme {
        switch self {
        case .theme(let id):
            return ThemeCatalog.theme(id: id) ?? ThemeCatalog.fallback
        case .mix(let id):
            let themes = ThemeCatalog.mix(id: id)?.themes ?? []
            return themes.isEmpty ? ThemeCatalog.fallback : themes[index % themes.count]
        case .custom(let id):
            return custom.first { $0.id.uuidString == id }?.cardTheme ?? ThemeCatalog.fallback
        }
    }
}
