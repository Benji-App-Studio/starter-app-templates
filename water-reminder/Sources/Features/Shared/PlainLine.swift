import SwiftUI

/// A symbol and one line of text, the symbol in a fixed column so lines align.
struct PlainLine: View {
    let symbol: String
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
