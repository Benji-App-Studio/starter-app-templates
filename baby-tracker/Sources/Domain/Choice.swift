import Foundation

/// A fixed set of answers with a drawing each: moods, meals, milk, routines.
protocol Choice: RawRepresentable, CaseIterable, Identifiable, Hashable where RawValue == String {
    var title: String { get }
    /// Asset name of the hand-drawn icon.
    var icon: String { get }
}

extension Choice {
    nonisolated var id: String { rawValue }
}
