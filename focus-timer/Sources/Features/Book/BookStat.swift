import SwiftUI

/// One figure at the top of the book, on its own small cream page.
struct BookStat: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.coral)
                .frame(height: Theme.Size.statSymbol)
            Text(value)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.fit)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.inkSoft)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.fit)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .padding(.horizontal, Theme.Spacing.xs)
        .frame(maxWidth: .infinity)
        .background(shape.fill(Theme.cream))
        .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
        .background(shape.fill(Theme.ink).offset(y: Theme.Edge.button))
        .padding(.bottom, Theme.Edge.button)
        .accessibilityElement(children: .combine)
    }
}
