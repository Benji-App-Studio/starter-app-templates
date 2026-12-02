import SwiftUI

/// The trial as three dated moments: today nothing is charged, a reminder before the end, the
/// first charge on the last day. Stacked at accessibility text sizes.
struct TrialTimeline: View {
    let days: Int
    let price: String?

    var body: some View {
        let moments = [
            (title: "Today", detail: "Nothing charged"),
            (title: "Day \(max(1, days - 2))", detail: "Reminder sent"),
            (title: "Day \(days)", detail: price.map { "\($0) billed" } ?? "First charge"),
        ]
        AdaptiveStack(verticalAlignment: .top, spacing: Theme.Spacing.sm) {
            ForEach(moments.enumerated(), id: \.offset) { index, moment in
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Circle()
                            .strokeBorder(Theme.accent, lineWidth: Theme.Size.selectedStroke)
                            .background(index == 0 ? Theme.accent : .clear, in: .circle)
                            .frame(width: Theme.Spacing.sm, height: Theme.Spacing.sm)
                        Text(moment.title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                    }
                    Text(moment.detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
