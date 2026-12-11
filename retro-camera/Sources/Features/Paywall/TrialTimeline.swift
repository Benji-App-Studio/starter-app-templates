import SwiftUI

/// Today, the reminder day and the last day, joined by a line. Days come from the plan's trial.
struct TrialTimeline: View {
    let trialDays: Int
    let price: String
    let remind: Bool

    private var rows: [(symbol: String, when: String, what: String)] {
        let reminderDay = max(trialDays - 1, 1)
        return [
            ("lock.open.fill", "Today", "Every film, light and border unlocks."),
            ("bell.fill", "In \(reminderDay) \(reminderDay == 1 ? "day" : "days")",
             remind ? "We send you a reminder that the trial is ending." : "The trial is nearly over. Cancel now if it is not for you."),
            ("star.fill", "In \(trialDays) days", "The trial ends and \(price) begins, unless you cancelled."),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    VStack(spacing: 0) {
                        Image(systemName: row.symbol)
                            .font(.callout)
                            // The circle is a fixed 40 pt, so the glyph stops growing with the text.
                            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                            .foregroundStyle(index == 0 ? Theme.onAccent : Theme.accent)
                            .frame(width: 40, height: 40)
                            .background(index == 0 ? Theme.accent : Theme.raised, in: .circle)
                        if index < rows.count - 1 {
                            Rectangle()
                                .fill(Theme.raised)
                                .frame(width: 4)
                                .frame(minHeight: Theme.Spacing.xl)
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(row.when)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(row.what)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.lg)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
