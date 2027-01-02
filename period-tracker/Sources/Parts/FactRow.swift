import SwiftUI

/// A name and what is known about it. The name keeps its own width, the rest belongs to the answer.
struct FactRow: View {
    let title: String
    let value: String
    var isStrong = true
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let isLarge = textSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Theme.Spacing.md))
        layout {
            Text(title).foregroundStyle(Theme.ink).fixedSize(horizontal: !isLarge, vertical: false)
            Text(value)
                .fontWeight(isStrong ? .semibold : .regular)
                .foregroundStyle(isStrong ? Theme.ink : Theme.secondary)
                .multilineTextAlignment(isLarge ? .leading : .trailing)
                .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .trailing)
        }
        .font(Theme.Typeface.body)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row - 4)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
