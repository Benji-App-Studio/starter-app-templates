import SwiftUI

/// A colour look for the app. It changes the accent family only (buttons, selection, rings,
/// charts); paper, ink and the status colours stay the same so every look reads the same way.
/// `ember` is the default and takes its accent from `Config/App.xcconfig`.
nonisolated enum Palette: String, CaseIterable, Identifiable, Sendable {
    case ember, forest, ocean, plum, graphite

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ember: "Ember"
        case .forest: "Forest"
        case .ocean: "Harbour"
        case .plum: "Plum"
        case .graphite: "Graphite"
        }
    }

    /// Leaves needed to unlock the look. PRO unlocks all of them.
    var price: Int {
        switch self {
        case .ember: 0
        case .forest: 150
        case .ocean: 150
        case .plum: 300
        case .graphite: 300
        }
    }

    var accentLight: UInt32 {
        switch self {
        case .ember: AppConfig.accentLight
        case .forest: 0x2F6E52
        case .ocean: 0x1F6690
        case .plum: 0x8A3A66
        case .graphite: 0x3B3F4A
        }
    }

    var accentDark: UInt32 {
        switch self {
        case .ember: AppConfig.accentDark
        case .forest: 0x7CC6A0
        case .ocean: 0x7DBBE6
        case .plum: 0xE28FBC
        case .graphite: 0xC9CEDB
        }
    }

    /// A pale wash of the accent behind selected rows and chips.
    var softLight: UInt32 {
        switch self {
        case .ember: 0xFBE7DF
        case .forest: 0xDFEEE5
        case .ocean: 0xDCEBF5
        case .plum: 0xF5E1EC
        case .graphite: 0xE6E8ED
        }
    }

    var softDark: UInt32 {
        switch self {
        case .ember: 0x3A211A
        case .forest: 0x1D3327
        case .ocean: 0x17303F
        case .plum: 0x3A1F2F
        case .graphite: 0x2B2E36
        }
    }
}

nonisolated extension EnvironmentValues {
    /// The look every `ThemeColor` resolves against. Set once at the root from `AppModel.palette`.
    @Entry var palette: Palette = .ember
}
