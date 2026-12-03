import SwiftUI

/// The first-run bubble above the Home tab: points at the pink + that adds a habit.
struct HomeTip: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Tap + to add a habit")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.small))
            Image(systemName: "arrowtriangle.down.fill")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.accent)
                .padding(.leading, Theme.Spacing.lg)
                .offset(y: -Theme.Spacing.xxs)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .padding(.bottom, Theme.Spacing.xxs)
    }
}
