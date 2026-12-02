import SwiftUI

/// One logged day: its name, items and grams, a bar filled toward the target, and its calories
/// (in the over color, with the word, when above the target).
struct DayTotalRow: View {
    let total: DayTotal
    let target: Int

    private var isOver: Bool { total.totals.calories > target }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(DayKey.title(for: total.day))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                AdaptiveStack(rowAlignment: .firstTextBaseline, stackedSpacing: Theme.Spacing.xxs) {
                    Text("^[\(total.totals.entries) item](inflect: true)")
                        .font(Theme.Typeface.caption)
                    GramsLine(protein: total.totals.protein, carbs: total.totals.carbs, fat: total.totals.fat)
                }
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                PanelBar(
                    fraction: target > 0 ? Double(total.totals.calories) / Double(target) : 0,
                    color: isOver ? Theme.over : Theme.ink
                )
                .padding(.top, Theme.Spacing.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text(total.totals.calories, format: .number)
                    .font(Theme.Typeface.headline.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(isOver ? Theme.over : Theme.ink)
                if isOver {
                    Text("over")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.over)
                }
            }
            Image(systemName: "chevron.right")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .bottom) {
            LabelRule(color: Theme.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
