import SwiftUI

/// One line of a card: a symbol, words, and what stands at the end.
struct SettingRow<Trailing: View>: View {
    let symbol: String
    let title: String
    var note: String?
    var color: Color = Theme.ink
    @ViewBuilder let trailing: Trailing
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let layout = textSize.isAccessibilitySize && Trailing.self != Image.self ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(color == Theme.ink ? Theme.accentInk : color)
                .frame(width: 28)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .accessibilityHidden(true)
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.Typeface.strong).foregroundStyle(color)
                    if let note { Text(note).font(Theme.Typeface.small).foregroundStyle(Theme.secondary) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                trailing
                    .font(Theme.Typeface.note)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}

extension SettingRow where Trailing == Image {
    /// A row that opens something.
    init(symbol: String, title: String, note: String? = nil, color: Color = Theme.ink, opens: String = "chevron.right") {
        self.init(symbol: symbol, title: title, note: note, color: color) { Image(systemName: opens) }
    }
}
