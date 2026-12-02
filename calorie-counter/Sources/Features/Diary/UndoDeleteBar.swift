import SwiftUI

/// A printed line above the pinned button after a food is deleted: what went, and Undo.
struct UndoDeleteBar: View {
    let name: String
    let onUndo: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            LabelRule(weight: Theme.Rule.medium)
            HStack(spacing: Theme.Spacing.sm) {
                Text("Deleted \(name)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TextLink(title: "Undo", underlined: true, action: onUndo)
                    .font(Theme.Typeface.callout.weight(.heavy))
                    .foregroundStyle(Theme.ink)
                    .accessibilityLabel("Undo delete")
            }
        }
        .accessibilityElement(children: .contain)
    }
}
