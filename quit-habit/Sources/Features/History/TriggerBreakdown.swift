import SwiftUI

/// What sets the cravings off, across every one logged: the most common triggers ranked, each with
/// a thin bar against the top one.
struct TriggerBreakdown: View {
    static let limit = 4
    let cravings: [Craving]

    var body: some View {
        let ranked = Array(Dictionary(grouping: cravings, by: \.trigger)
            .map { (id: $0.key, count: $0.value.count) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : (CravingTrigger.label(for: $0.id) ?? "") < (CravingTrigger.label(for: $1.id) ?? "") }
            .prefix(Self.limit))
        let top = max(1, ranked.first?.count ?? 1)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(ranked.enumerated(), id: \.element.id) { index, entry in
                TriggerShareRow(triggerID: entry.id, count: entry.count, share: Double(entry.count) / Double(top), isTop: index == 0)
            }
        }
    }
}
