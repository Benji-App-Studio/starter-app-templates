import SwiftUI

/// The seven cloth and app colors, in the order the pickers show them.
enum TaskColor: String, CaseIterable, Identifiable, Codable, Sendable {
    case coral, apricot, butter, sage, indigo, teal, plum

    var id: String { rawValue }

    /// For buttons, icons and words: strong enough for white words in light and dark words in dark.
    var color: Color {
        switch self {
        case .coral: Color(light: 0xB9402F, dark: 0xF4907F)
        case .apricot: Color(light: 0xA3560D, dark: 0xF6AE6D)
        case .butter: Color(light: 0x7E6000, dark: 0xEDC24A)
        case .sage: Color(light: 0x36763F, dark: 0x7CC490)
        case .indigo: Theme.accent
        case .teal: Color(light: 0x1A706D, dark: 0x4CB8B2)
        case .plum: Color(light: 0x82419C, dark: 0xC596D8)
        }
    }

    /// The cloth itself. Ink reads on it in both looks.
    var cloth: Color {
        switch self {
        case .coral: Color(light: 0xF9BFB3, dark: 0x6E3932)
        case .apricot: Color(light: 0xFBCF9C, dark: 0x664322)
        case .butter: Color(light: 0xF8E196, dark: 0x594A1A)
        case .sage: Color(light: 0xBDE0BC, dark: 0x33553B)
        case .indigo: Color(light: Self.mix(AppConfig.accentLight, 0xFFFFFF, 0.62),
                            dark: Self.mix(AppConfig.accentDark, 0x101226, 0.7))
        case .teal: Color(light: 0xADDDD8, dark: 0x23504E)
        case .plum: Color(light: 0xE0C3EA, dark: 0x553962)
        }
    }

    /// The sign and the tick on the cloth: the strong color, pulled towards the ink.
    var sign: Color { color.mix(with: Theme.ink, by: 0.45) }

    /// The woven pattern and the hem.
    var thread: Color {
        switch self {
        case .coral: Color(light: 0xE4705E, dark: 0xD08176)
        case .apricot: Color(light: 0xE58F3C, dark: 0xCC9055)
        case .butter: Color(light: 0xD3A51E, dark: 0xBFA348)
        case .sage: Color(light: 0x5DAE73, dark: 0x7DB08A)
        case .indigo: Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
        case .teal: Color(light: 0x23938F, dark: 0x58ABA6)
        case .plum: Color(light: 0x9A56B5, dark: 0xB283C5)
        }
    }

    var weave: Weave {
        switch self {
        case .coral: .stripes
        case .apricot: .check
        case .butter: .dots
        case .sage: .pinstripe
        case .indigo: .bands
        case .teal: .twill
        case .plum: .crosses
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

    private static func mix(_ a: UInt32, _ b: UInt32, _ part: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let first = Double((a >> shift) & 0xFF), second = Double((b >> shift) & 0xFF)
            return UInt32((first + (second - first) * part).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}
