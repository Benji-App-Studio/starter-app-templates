import SwiftUI

/// A round note button beside the headstock. Cyan while it is the string being tuned, green once
/// it has reached tune.
struct StringButton: View {
    let name: String
    let isActive: Bool
    let isTuned: Bool
    let action: () -> Void

    private var fill: Color {
        if isActive { return isTuned ? Theme.success : Theme.accent }
        return Theme.well
    }

    private var ink: Color {
        if isActive { return isTuned ? Theme.onSuccess : Theme.onAccent }
        return isTuned ? Theme.success : Theme.ink
    }

    var body: some View {
        Button(action: action) {
            Text(name)
                .font(Theme.Typeface.headline)
                .foregroundStyle(ink)
                .frame(width: Theme.Size.stringButton, height: Theme.Size.stringButton)
                .background(fill, in: .circle)
                .overlay {
                    Circle().stroke(isTuned ? Theme.success : Theme.hairline, lineWidth: Theme.Stroke.selected)
                }
                .neonGlow(isTuned ? Theme.success : Theme.accent, isOn: isActive)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel("String \(name)")
        .accessibilityValue(isTuned ? "In tune" : "")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
