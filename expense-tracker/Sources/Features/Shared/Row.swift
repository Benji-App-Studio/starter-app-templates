import SwiftUI

/// A row of a card: words on the left, whatever belongs to them on the right. The right side goes
/// under the words when the text is very large.
struct Row<Value: View>: View {
    let title: String
    var symbol: String?
    var tint: Color = Theme.ink
    /// The right side is only a small mark, which always has space there.
    var isMark = false
    @ViewBuilder let value: Value
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacks = typeSize.isAccessibilitySize && !isMark
        let layout = stacks
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 17))
                        .foregroundStyle(tint)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(tint == Theme.over ? Theme.over : Theme.ink)
                    .multilineTextAlignment(.leading)
            }
            if !stacks { Spacer(minLength: Theme.Spacing.xs) }
            value
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
        .padding(.vertical, typeSize.isAccessibilitySize ? Theme.Spacing.xs : 0)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
        .contentShape(.rect)
    }
}

/// The value of a row that opens a menu or a page.
struct RowValue: View {
    let text: String
    var symbol = "chevron.up.chevron.down"

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Text(text)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
            Image(systemName: symbol)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
    }
}
