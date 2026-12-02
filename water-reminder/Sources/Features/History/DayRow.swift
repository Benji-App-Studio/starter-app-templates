import SwiftUI

/// One day: its name, how much against its goal, a small level bar and a check when reached.
struct DayRow: View {
    let summary: DaySummary
    let today: String
    let unit: VolumeUnit

    private var title: String {
        if summary.day == today { return "Today" }
        if summary.day == DayKey.adding(-1, to: today) { return "Yesterday" }
        return DayKey.date(for: summary.day).formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var percent: Int { Int((Double(summary.totalMl) / Double(max(1, summary.goalMl)) * 100).rounded()) }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                Text("\(Volume.amount(summary.totalMl, in: unit)) of \(Volume.amount(summary.goalMl, in: unit))")
                    .font(Theme.Typeface.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            // The bar is a picture of the line beside it; at accessibility sizes the text needs the room.
            if !dynamicTypeSize.isAccessibilitySize {
                LevelTrack(fraction: summary.fraction, reached: summary.reached)
            }
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Theme.accentInk)
                .opacity(summary.reached ? 1 : 0)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
        .accessibilityValue(summary.reached ? "\(percent) percent, goal reached" : "\(percent) percent")
    }
}
