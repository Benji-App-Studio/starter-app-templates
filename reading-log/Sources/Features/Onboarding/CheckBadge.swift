import SwiftUI

/// The small filled check that sits inside a chosen card, on its right. It fades in when chosen and
/// is gone otherwise.
struct CheckBadge: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            if isOn {
                Circle()
                    .fill(Theme.accent)
                    .overlay {
                        Image(systemName: "checkmark")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Theme.onAccent)
                    }
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
            }
        }
        .frame(width: Theme.Spacing.lg, height: Theme.Spacing.lg)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
