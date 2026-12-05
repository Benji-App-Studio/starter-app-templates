import SwiftUI

extension View {
    /// The white rounded card every dashboard block and list group sits on.
    func cardSurface(radius: CGFloat = Theme.Radius.card) -> some View {
        background(Theme.surface, in: .rect(cornerRadius: radius))
            .clipShape(.rect(cornerRadius: radius))
            .shadow(color: Theme.ink.opacity(0.05), radius: 10, y: 3)
    }
}
