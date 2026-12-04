import SwiftUI

/// A selectable word chip: plum when on, a quiet fill when off.
struct Chip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.subheadline.weight(isOn ? .semibold : .regular))
                .foregroundStyle(isOn ? Theme.onPlum : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget - 6)
                .background(isOn ? Theme.plum : Theme.fill, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
