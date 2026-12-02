import SwiftUI

/// One month in the report chart. The whole column, label included, is the tap target.
struct PeriodBar: View {
    let total: PeriodTotal
    let share: Double
    let color: Color
    let isSelected: Bool
    let height: CGFloat
    let currency: String
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A month with spending never draws shorter than this, so it reads as a bar.
    private static let minHeight: CGFloat = 4

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                RoundedRectangle(cornerRadius: Theme.Radius.cell)
                    .fill(color)
                    .frame(height: max(Self.minHeight, height * share))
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
}
