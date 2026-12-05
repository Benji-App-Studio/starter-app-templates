import SwiftUI

/// The small filled check that sits on the corner of a chosen card. It scales in when chosen and
/// is gone otherwise.
struct CheckBadge: View {
    let isOn: Bool

    var body: some View {
        Image(systemName: "checkmark")
            .font(.caption2.weight(.bold))
            .foregroundStyle(Theme.onAccent)
            .frame(width: Theme.Spacing.lg, height: Theme.Spacing.lg)
            .background(Theme.accent, in: .circle)
            .overlay { Circle().strokeBorder(Theme.background, lineWidth: Theme.Stroke.selected) }
            .scaleEffect(isOn ? 1 : 0.4)
            .opacity(isOn ? 1 : 0)
            .animation(Motion.quick, value: isOn)
            .accessibilityHidden(true)
    }
}
