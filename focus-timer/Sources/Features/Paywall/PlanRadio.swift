import SwiftUI

/// A ring that fills with the accent when its row is chosen.
struct PlanRadio: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? Theme.accent : Theme.ink.opacity(Theme.Opacity.outline), lineWidth: Theme.Stroke.selected)
            Circle()
                .fill(Theme.accent)
                .padding(Theme.Spacing.xxs)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: Theme.Size.radio, height: Theme.Size.radio)
        .accessibilityHidden(true)
    }
}
