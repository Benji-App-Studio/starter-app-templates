import SwiftUI

/// The typefaces a theme can use. All ship with iOS, so nothing is bundled.
enum CardFont: String, CaseIterable, Identifiable {
    case serif, serifItalic, rounded, sans, mono, didot, typewriter, futura, script, copperplate, avenir, baskerville

    var id: String { rawValue }

    var title: String {
        switch self {
        case .serif: "Serif"
        case .serifItalic: "Italic"
        case .rounded: "Rounded"
        case .sans: "Sans"
        case .mono: "Mono"
        case .didot: "Didot"
        case .typewriter: "Typewriter"
        case .futura: "Futura"
        case .script: "Script"
        case .copperplate: "Copperplate"
        case .avenir: "Light"
        case .baskerville: "Baskerville"
        }
    }

    /// The caller passes a size it already scaled for Dynamic Type.
    func font(size: CGFloat) -> Font {
        switch self {
        case .serif: .system(size: size, weight: .regular, design: .serif)
        case .serifItalic: .system(size: size, weight: .regular, design: .serif).italic()
        case .rounded: .system(size: size, weight: .semibold, design: .rounded)
        case .sans: .system(size: size, weight: .semibold)
        case .mono: .system(size: size * 0.86, weight: .medium, design: .monospaced)
        case .didot: .custom("Didot", fixedSize: size)
        case .typewriter: .custom("AmericanTypewriter", fixedSize: size * 0.92)
        case .futura: .custom("Futura-Medium", fixedSize: size * 0.9)
        case .script: .custom("SnellRoundhand-Bold", fixedSize: size * 1.12)
        case .copperplate: .custom("Copperplate", fixedSize: size * 0.94)
        case .avenir: .custom("AvenirNext-UltraLight", fixedSize: size * 1.04)
        case .baskerville: .custom("Baskerville-SemiBoldItalic", fixedSize: size * 1.04)
        }
    }
}
