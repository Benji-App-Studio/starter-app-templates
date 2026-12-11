import Foundation

/// Sheets Home can raise. One at a time.
enum HomeSheet: Identifiable {
    case library
    case search
    case settings
    case survey
    case customize(UUID)
    case unlock(UUID)

    var id: String {
        switch self {
        case .library: "library"
        case .search: "search"
        case .settings: "settings"
        case .survey: "survey"
        case .customize(let id): "customize-\(id)"
        case .unlock(let id): "unlock-\(id)"
        }
    }
}
