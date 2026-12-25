import SwiftUI

/// A selectable word chip: plum when on, a quiet fill when off.
struct Chip: View {
    let title: String
    let isOn: Bool
    /// `.card` sits on a fill (white when off, with a hairline); `.fill` sits on a card.
    var style: Style = .fill
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.subheadline.weight(isOn ? .semibold : .regular))
                .foregroundStyle(isOn ? Theme.onPlum : (style == .card ? Theme.secondary : Theme.ink))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget - 6)
                .background(isOn ? Theme.plum : (style == .card ? Theme.card : Theme.fill), in: .capsule)
                .overlay {
                    if style == .card && !isOn { Capsule().stroke(Theme.hairline) }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    enum Style { case fill, card }
}
