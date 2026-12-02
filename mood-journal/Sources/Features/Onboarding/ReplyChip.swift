import SwiftUI

/// An answer offered like a reply in a conversation. The chosen one is set in ink.
struct ReplyChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(Theme.Typeface.body)
                .foregroundStyle(isSelected ? Theme.paper : Theme.ink)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                .background(isSelected ? Theme.ink : Theme.lifted.opacity(Theme.Opacity.writing), in: .rect(cornerRadius: Theme.Radius.chip))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.chip)
                        .strokeBorder(isSelected ? .clear : Theme.hairline, lineWidth: Theme.Size.hairline)
                }
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
