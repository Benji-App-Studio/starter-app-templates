import SwiftUI

/// The look of a tag: an icon and a word in a soft rounded outline. With a tint it is filled
/// faintly in that colour; without, it is a quiet outline.
struct TagChipLabel: View {
    let label: String
    let symbol: String?
    let tint: Color?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            if let symbol {
                Image(systemName: symbol)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(tint ?? Theme.secondary)
                    .accessibilityHidden(true)
            }
            Text(label)
                .font(Theme.Typeface.label)
                .foregroundStyle(tint == nil ? Theme.secondary : Theme.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.tapTarget)
        .background((tint ?? .clear).opacity(Theme.Opacity.chipFill), in: .rect(cornerRadius: Theme.Radius.chip))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.chip)
                .strokeBorder(tint?.opacity(Theme.Opacity.chipEdge) ?? Theme.hairline, lineWidth: Theme.Size.hairline)
        }
        .contentShape(.rect)
    }
}
