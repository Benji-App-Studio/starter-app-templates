import SwiftUI

/// A picture, words and an amount in one row. With very large text the amount goes under the words.
struct MoneyRow<Words: View>: View {
    let symbol: String
    let colorIndex: Int
    let amount: String
    var tint: Color = Theme.ink
    var opens = false
    @ViewBuilder let words: Words

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacks = typeSize.isAccessibilitySize
        let layout = stacks
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        HStack(spacing: Theme.Spacing.sm) {
            CategoryDisc(symbol: symbol, colorIndex: colorIndex)
            layout {
                VStack(alignment: .leading, spacing: 2) { words }
                    .lineLimit(stacks ? 3 : 1)
                    .multilineTextAlignment(.leading)
                if !stacks { Spacer(minLength: Theme.Spacing.xs) }
                Text(amount)
                    .font(Theme.Typeface.amount)
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
                    .layoutPriority(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if opens { Chevron() }
        }
    }
}
