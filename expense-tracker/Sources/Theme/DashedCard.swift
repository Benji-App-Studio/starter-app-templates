import SwiftUI

extension View {
    /// Wraps content in the dashed outline Fleur-style planners use for empty states and accounts.
    func dashedCard(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .strokeBorder(Theme.rule, style: Theme.Stroke.dash)
            }
    }

    /// A soft paper card with a faint accent edge, for prompts and the premium card.
    func paperCard(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .strokeBorder(Theme.accent.opacity(0.25), lineWidth: Theme.Stroke.hairline)
            }
    }
}
