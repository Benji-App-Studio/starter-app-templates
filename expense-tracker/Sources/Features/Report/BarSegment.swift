import SwiftUI

/// One category's slice of the selected month's bar in the report chart.
struct BarSegment: Identifiable {
    let id: String
    let color: Color
    /// Share of the bar, 0...1.
    let share: Double

    /// The selected month's categories, biggest first, so the biggest sits at the foot of the bar.
    static func make(from summary: PeriodSummary) -> [BarSegment] {
        guard summary.spentCents > 0 else { return [] }
        return BreakdownItem.make(from: summary).map { item in
            BarSegment(id: item.id, color: Theme.tint(for: item.category), share: Double(item.cents) / Double(summary.spentCents))
        }
    }
}
