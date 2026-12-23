import SwiftUI

/// A category on Home: disc, name and amount. A short bar under the amount fills in the category's
/// colour as its budget is used (red once over); a dashed rule separates the rows.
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
                VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text(model.money(amount))
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle((fraction ?? 0) > 1 ? Theme.over : Theme.ink)
                        .lineLimit(1)
                        .background(alignment: .bottom) { usageBar.offset(y: Theme.Spacing.xxs + 2) }
                    if let limit = category.limit {
                        Text("of \(model.money(limit))")
                            .font(Theme.Typeface.footnote.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                            .padding(.top, Theme.Spacing.xs)
                    }
                }
            }
            DashedRule()
                .padding(.leading, Theme.Size.disc + Theme.Spacing.sm)
        }
        .padding(.top, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
        .accessibilityValue(fraction.map { "\(Int(($0 * 100).rounded())) percent of budget" } ?? "")
    }

    /// As wide as the amount: a pale track in the category colour, filled by the share spent.
    @ViewBuilder private var usageBar: some View {
        if let fraction {
            let color = fraction > 1 ? Theme.over : Theme.color(category.colorIndex)
            Capsule()
                .fill(color.opacity(0.25))
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(color)
                            .frame(width: proxy.size.width * min(max(fraction, 0), 1))
                    }
                }
                .frame(height: 2)
                .animation(Motion.fill, value: fraction)
                .accessibilityHidden(true)
        }
    }
}
