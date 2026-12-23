import SwiftUI

/// Every record, newest first, grouped by month.
struct AttackListPane: View {
    let attacks: [Attack]

    private var groups: [(month: Date, attacks: [Attack])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: attacks) { calendar.dateInterval(of: .month, for: $0.start)?.start ?? $0.start }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(groups, id: \.month) { group in
                HStack {
                    Text(group.month, format: .dateTime.month(.wide).year())
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text(group.attacks.count == 1 ? "1 attack" : "\(group.attacks.count) attacks")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .padding(.top, Theme.Spacing.sm)
                .accessibilityAddTraits(.isHeader)
                ForEach(group.attacks) { attack in
                    AttackRow(attack: attack)
                }
            }
        }
    }
}
