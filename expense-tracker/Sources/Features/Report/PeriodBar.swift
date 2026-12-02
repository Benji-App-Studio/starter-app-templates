import SwiftUI

/// One month in the report chart. The whole column, label included, is the tap target. The
/// selected month is drawn as a stack of its categories in their tints, biggest at the foot, so the
/// bar and the breakdown under the chart read as one.
struct PeriodBar: View {
    let total: PeriodTotal
    let share: Double
    let color: Color
    /// Empty for every month but the selected one, and for a selected month over budget, which keeps
    /// the over color.
    var segments: [BarSegment] = []
    let isSelected: Bool
    let height: CGFloat
    let currency: String
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let minHeight = Theme.Size.minBar

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                bar
                    .frame(height: barHeight)
                    .frame(height: height, alignment: .bottom)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(Theme.rule).frame(height: Theme.Stroke.rule)
                    }
                    .animation(reduceMotion ? nil : Motion.count, value: share)
                    .animation(Motion.quick, value: color)
                Text(total.period.shortLabel)
                    .font(Theme.Typeface.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(total.period.monthName)
        .accessibilityValue(Money.format(total.spentCents, currency: currency))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var barHeight: CGFloat { max(Self.minHeight, height * share) }

    @ViewBuilder private var bar: some View {
        if segments.isEmpty || barHeight < Theme.Size.minStackedBar {
            RoundedRectangle(cornerRadius: Theme.Radius.cell)
                .fill(color)
        } else {
            // A paper hairline between slices, like ruled cells in one column.
            let gaps = Theme.Stroke.rule * CGFloat(segments.count - 1)
            let usable = max(0, barHeight - gaps)
            VStack(spacing: Theme.Stroke.rule) {
                ForEach(segments.reversed()) { segment in
                    Rectangle()
                        .fill(segment.color)
                        .frame(height: usable * segment.share)
                }
            }
            .frame(height: barHeight, alignment: .bottom)
            .clipShape(.rect(cornerRadius: Theme.Radius.cell))
        }
    }
}
