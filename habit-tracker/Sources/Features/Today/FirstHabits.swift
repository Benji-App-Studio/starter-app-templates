import SwiftUI

/// The empty Today: the starter habits for the chosen focus, one tap each, or write your own.
struct FirstHabits: View {
    let starters: [Starter]
    let onAdd: (Starter) -> Void
    let onCreate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                DotsMark(filled: 0, size: Theme.Size.emptyMark)
                Text("Your grid is empty. Add a habit and today becomes the first dot.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Quick add")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(starters, id: \.self) { starter in
                    StarterRow(starter: starter) { onAdd(starter) }
                }
            }

            Button(action: onCreate) {
                Text("Write my own")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
        }
    }
}
