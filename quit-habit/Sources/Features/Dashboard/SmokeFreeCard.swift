import SwiftUI

/// "Smoke-free for" days, hours, minutes and seconds.
struct SmokeFreeCard: View {
    let elapsed: TimeInterval

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label(Metric.smokeFree.title, systemImage: Metric.smokeFree.symbol)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.md) { units }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) { units }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Metric.smokeFree.title)
        .accessibilityValue(Duration.seconds(Int(elapsed) / 60 * 60).formatted(.units(allowed: [.days, .hours, .minutes], width: .wide)))
    }

    @ViewBuilder private var units: some View {
        let total = Int(elapsed)
        unit(total / 86_400, "d")
        unit(total % 86_400 / 3_600, "h")
        unit(total % 3_600 / 60, "m")
        unit(total % 60, "s")
    }

    private func unit(_ value: Int, _ suffix: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
            Text("\(value)")
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(suffix)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
        }
    }
}
