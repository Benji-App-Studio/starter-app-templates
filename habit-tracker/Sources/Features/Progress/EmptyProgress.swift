import SwiftUI

/// Progress before any habit exists: one drawn object, one sentence, one action.
struct EmptyProgress: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            DotsMark(filled: 1, size: Theme.Size.emptyMark)
            Text("Nothing to chart yet. Check off a habit on Today and this week starts to fill in.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            Button(action: onAdd) {
                Text("Add a habit")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
        }
    }
}
