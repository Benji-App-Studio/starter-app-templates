import SwiftUI

/// A coloured tile with a symbol in a round well and one line of words: the + menu and the craving
/// alternatives. Put them in an `EvenGrid`.
struct ToolTile: View {
    let title: String
    let symbol: String
    let tint: Color
    var isSelected = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            IconWell(symbol: symbol, tint: tint)
            Text(title)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card(tint: tint.opacity(isSelected ? 0.14 : 0.05), fillsHeight: true)
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(isSelected ? tint : .clear, lineWidth: Theme.Stroke.selected)
        }
        .contentShape(.rect)
        .animation(Motion.quick, value: isSelected)
    }
}
