import Foundation

enum ThemeTag: String, CaseIterable, Identifiable {
    case photos, colors, dark, seasonal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .photos: "Photos"
        case .colors: "Colors"
        case .dark: "Dark"
        case .seasonal: "Seasonal"
        }
    }
}
