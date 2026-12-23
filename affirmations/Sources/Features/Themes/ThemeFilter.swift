import Foundation

/// The chips at the top of the themes sheet.
enum ThemeFilter: Hashable, Identifiable, CaseIterable {
    case all
    case tag(ThemeTag)
    case recent

    static let allCases: [ThemeFilter] = [.all] + ThemeTag.allCases.map(ThemeFilter.tag) + [.recent]

    var id: String { title }

    var title: String {
        switch self {
        case .all: "All"
        case .tag(let tag): tag.title
        case .recent: "Recent"
        }
    }
}
