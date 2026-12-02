import SwiftUI

/// Today, the reminder and the first charge, marked like ticks on a dial so the trial has no surprises.
struct TrialTimeline: View {
    let days: Int

    private var stops: [(title: String, body: String)] {
        [
            ("Today", "Nothing charged"),
            ("Day \(max(1, days - 2))", "Reminder sent"),
            ("Day \(days)", "First charge"),
        ]
    }

    var body: some View {
        AdaptiveStack(rowAlignment: .top, columnSpacing: Theme.Spacing.md) {
            ForEach(stops.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Capsule()
                        .fill(index == 0 ? Theme.accent : Theme.ink.opacity(Theme.Opacity.futureTick))
                        .frame(width: Theme.Size.progressTick.width, height: Theme.Size.progressTick.height)
                    Text(stops[index].title)
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                    Text(stops[index].body)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
