import SwiftUI

/// The system font designs offered for card text. System is free; the rest come with Pro.
enum CardFont: String, CaseIterable, Identifiable {
    case system, rounded, serif, mono

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .rounded: "Rounded"
        case .serif: "Serif"
        case .mono: "Monospaced"
        }
    }

    var design: Font.Design {
        switch self {
        case .system: .default
        case .rounded: .rounded
        case .serif: .serif
        case .mono: .monospaced
        }
    }

    var isPro: Bool { self != .system }
}
