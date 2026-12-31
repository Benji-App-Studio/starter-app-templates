import SwiftUI

/// A day's totals as a card of rows: the kind, how often, and what it came to.
struct DayTotals: View {
    let totals: [KindTotal]

    var body: some View {
        FormGroup {
            ForEach(totals) { total in
                HStack(spacing: Theme.Spacing.sm) {
                    KindBadge(kind: total.kind)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(total.kind.title)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                        if !total.lines.isEmpty {
                            Text(total.lines.joined(separator: ", "))
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    Text("\(total.count)")
                        .font(Theme.Typeface.metric)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.row)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
