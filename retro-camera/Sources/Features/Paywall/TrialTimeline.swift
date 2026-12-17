import SwiftUI

/// Today, the reminder day and the last day. The markers sit in one ink capsule that runs down the
/// left, like the reference. Days come from the plan's trial.
struct TrialTimeline: View {
    let trialDays: Int
    let price: String
    let remind: Bool

    private var rows: [(symbol: String, when: String, what: String)] {
        let reminderDay = max(trialDays - 1, 1)
        return [
            ("lock.open.fill", "Today", "Every film, light leak, border and mix opens up. Save your own looks."),
            ("bell.fill", "In \(reminderDay) \(reminderDay == 1 ? "day" : "days")",
             remind ? "Still free. We send a reminder that the trial is ending." : "Still free. Cancel now if it is not for you."),
            ("checkmark", "In \(trialDays) days", "The trial ends and \(price) begins, unless you cancelled before."),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    Image(systemName: row.symbol)
                        .accessibilityHidden(true)
                        .font(.callout.weight(.semibold))
                        // The capsule is a fixed 40 pt wide, so the glyph stops growing with the text.
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .foregroundStyle(Theme.background)
                        .frame(width: 40, height: 44)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .background(alignment: .top) {
                            UnevenRoundedRectangle(
                                topLeadingRadius: index == 0 ? 20 : 0,
                                bottomLeadingRadius: index == rows.count - 1 ? 20 : 0,
                                bottomTrailingRadius: index == rows.count - 1 ? 20 : 0,
                                topTrailingRadius: index == 0 ? 20 : 0
                            )
                            .fill(Theme.ink)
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
                    .padding(.top, 10)
                    .padding(.bottom, Theme.Spacing.lg)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
