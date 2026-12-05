import SwiftUI

/// The seven task and app colors, in the order the pickers show them.
enum TaskColor: String, CaseIterable, Identifiable, Codable, Sendable {
    case coral, apricot, butter, sage, indigo, teal, plum

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .coral: Color(light: 0xEE7768, dark: 0xF4907F)
        case .apricot: Color(light: 0xF29A4E, dark: 0xF6AE6D)
        case .butter: Color(light: 0xDDAA1F, dark: 0xEDC24A)
        case .sage: Color(light: 0x5DAE73, dark: 0x7CC490)
        case .indigo: Theme.accent
        case .teal: Color(light: 0x23938F, dark: 0x4CB8B2)
        case .plum: Color(light: 0x9A56B5, dark: 0xB57ECB)
        }
    }

    var name: String {
        switch self {
        case .coral: "Coral"
        case .apricot: "Apricot"
        case .butter: "Butter"
        case .sage: "Sage"
        case .indigo: "Indigo"
        case .teal: "Teal"
        case .plum: "Plum"
        }
    }
}
