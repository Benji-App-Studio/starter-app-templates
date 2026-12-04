import SwiftUI

nonisolated enum AvatarBackground: String, Codable, CaseIterable, Identifiable, Sendable {
    case sky, mint, butter, blush, lilac, peach, cloud

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    @MainActor var color: Color {
        switch self {
        case .sky: Color(light: 0xCFE2FF, dark: 0x3A4E9C)
        case .mint: Color(light: 0xCDEFE2, dark: 0x255F4C)
        case .butter: Color(light: 0xFFF0C2, dark: 0x6B5A22)
        case .blush: Color(light: 0xFFD9DE, dark: 0x6E3443)
        case .lilac: Color(light: 0xE4DBFF, dark: 0x4D3F86)
        case .peach: Color(light: 0xFFE0CC, dark: 0x7A4A2E)
        case .cloud: Color(light: 0xE9EDF5, dark: 0x3A4160)
        }
    }
}
