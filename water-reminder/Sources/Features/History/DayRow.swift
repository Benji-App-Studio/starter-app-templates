import SwiftUI

/// One day: a small glass filled to its share of that day's goal, its name and amount, and on the
/// right the share with a word for where it landed ("Goal met", "300 ml over", "450 ml short").
/// At accessibility text sizes the share moves under the name.
struct DayRow: View {
    let summary: DaySummary
    let today: String
    let unit: VolumeUnit

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var title: String {
        if summary.day == today { return "Today" }
        if summary.day == DayKey.adding(-1, to: today) { return "Yesterday" }
        return DayKey.date(for: summary.day).formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    private var percent: Int { Int((Double(summary.totalMl) / Double(max(1, summary.goalMl)) * 100).rounded()) }

    private var status: String {
        let difference = abs(summary.totalMl - summary.goalMl)
        if summary.reached {
            return difference >= Volume.overNoticeMl ? "\(Volume.amount(difference, in: unit)) over" : "Goal met"
        }
        let left = Volume.amount(difference, in: unit)
        return summary.day == today ? "\(left) to go" : "\(left) short"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            StillGlass(level: summary.fraction)
                .frame(width: Theme.Size.rowGlass)
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.body.weight(.medium))
                        .foregroundStyle(Theme.ink)
                    Text("\(Volume.amount(summary.totalMl, in: unit)) of \(Volume.amount(summary.goalMl, in: unit))")
                        .font(Theme.Typeface.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                        .minimumScaleFactor(Theme.Scale.line)
                }
                if !dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                }
                VStack(alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .trailing, spacing: Theme.Spacing.xxs) {
                    Text("\(percent)%")
                        .font(Theme.Typeface.numeralRow)
                        .monospacedDigit()
                        .foregroundStyle(summary.reached ? Theme.accentInk : Theme.ink)
                    Text(status)
                        .font(Theme.Typeface.caption.weight(summary.reached ? .semibold : .regular))
                        .monospacedDigit()
                        .foregroundStyle(summary.reached ? Theme.accentInk : Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.line)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
