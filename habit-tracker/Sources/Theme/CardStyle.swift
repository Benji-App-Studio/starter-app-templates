import SwiftUI

extension View {
    /// A group on its own piece of paper: rows, numbers, settings.
    func card(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
    }

    /// A sheet of print paper: nearly square corners and a soft shadow of the paper itself.
    func sheetOfPaper() -> some View {
        background {
            RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                .fill(Theme.paper)
                .shadow(color: Theme.shadow, radius: 7, y: 3)
        }
    }
}
