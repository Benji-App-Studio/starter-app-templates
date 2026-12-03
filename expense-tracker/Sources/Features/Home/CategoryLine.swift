import SwiftUI

/// A category on Home: disc, name and amount, with a dashed rule under it that fills in the
/// category's colour as its budget is used (red once over).
struct CategoryLine: View {
    @Environment(AppModel.self) private var model
    let category: Category
    let amount: Double

    private var fraction: Double? {
        guard let limit = category.limit, limit > 0 else { return nil }
        return amount / limit
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex)
                Text(category.name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Spacer(minLength: Theme.Spacing.xs)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(model.money(amount))
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle((fraction ?? 0) > 1 ? Theme.over : Theme.ink)
                    if let limit = category.limit {
                        Text("of \(model.money(limit))")
                            .font(Theme.Typeface.footnote.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
            ZStack(alignment: .leading) {
                DashedRule()
                if let fraction {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(fraction > 1 ? Theme.over : Theme.color(category.colorIndex))
                            .frame(width: proxy.size.width * min(fraction, 1), height: 2)
                            .frame(maxHeight: .infinity)
                    }
                    .frame(height: 2)
                    .animation(Motion.fill, value: fraction)
                }
            }
            .padding(.leading, Theme.Size.disc + Theme.Spacing.sm)
            .accessibilityHidden(true)
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }
}
