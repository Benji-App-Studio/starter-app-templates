import SwiftUI

/// The next marker on the trail and how far along the way to it this run is.
struct NextMilestoneRow: View {
    let progress: MilestoneProgress

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Image(systemName: "flag.fill")
                    .font(.footnote)
                    .foregroundStyle(Theme.gold)
                    .accessibilityHidden(true)
                Text(progress.next.map { "Next: \($0.title)" } ?? "Every milestone reached")
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Spacer(minLength: Theme.Spacing.xs)
                if progress.next != nil {
                    Text("in \(DurationText.long(progress.remaining))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.goldInk)
                        .monospacedDigit()
                        .lineLimit(1)
                }
            }
            MeterBar(value: progress.progress, tint: Theme.gold)
        }
        .accessibilityElement(children: .combine)
    }
}
