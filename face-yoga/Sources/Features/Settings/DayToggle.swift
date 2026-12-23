import SwiftUI

/// A round weekday toggle: "Mon", filled when the reminder rings that day.
struct DayToggle: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.tapTarget)
                .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
                .contentShape(.capsule)
                .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
