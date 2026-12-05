import Foundation

/// A pickable value shown as a round icon or a chip: diaper type, meal, mood and the rest.
protocol Choice: RawRepresentable, CaseIterable, Identifiable, Hashable where RawValue == String {
    var title: String { get }
    /// Asset name of the hand-drawn icon, or an SF Symbol when `usesSymbol` is true.
    var icon: String { get }
}

extension Choice {
    nonisolated var id: String { rawValue }
    var usesSymbol: Bool { !icon.contains("-") }
}
