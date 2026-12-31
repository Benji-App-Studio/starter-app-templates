import SwiftUI

/// A name on the left and its value on the right; the value drops below it when the text is large.
struct ValueLine<Value: View>: View {
    let title: String
    @ViewBuilder let value: Value

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.sm) {
                name
                Spacer(minLength: Theme.Spacing.sm)
                content.fixedSize()
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                name
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.valueLine)
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(title).font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
    }

    private var content: some View {
        HStack(spacing: Theme.Spacing.xs) { value }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
    }
}
