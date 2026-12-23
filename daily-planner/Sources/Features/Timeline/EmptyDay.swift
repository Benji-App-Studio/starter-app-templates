import SwiftUI

/// A day with nothing on it yet.
struct EmptyDay: View {
    let isPast: Bool
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(decorative: "lumi-plan")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .accessibilityHidden(true)
            Text(isPast ? "Nothing was planned this day." : "A blank page.")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text(isPast ? "Pick another day in the strip above." : "Add a task and give this day a shape.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            if !isPast {
                AddTaskPill(action: onAdd)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.section)
    }
}
