import SwiftUI

/// A text tile that is either on (filled) or off (outlined). Used by Content preferences and
/// Gender identity.
struct ChoiceTile: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: 72)
                .background(isSelected ? Theme.petal : Theme.surface.opacity(0.4), in: .rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isSelected ? Theme.action : Theme.muted.opacity(0.5), lineWidth: isSelected ? 1.5 : 1)
                }
                .overlay(alignment: .topTrailing) {
                    SelectionMark(isSelected: isSelected, size: 20)
                        .opacity(isSelected ? 1 : 0)
                        .padding(Theme.Spacing.xs)
                }
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
