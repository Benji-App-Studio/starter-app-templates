import SwiftUI

extension View {
    /// A card: surface fill, the card corner and a hairline edge.
    func cardBackground(radius: CGFloat = Theme.Radius.card, fill: Color = Theme.surface) -> some View {
        background(fill, in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
            }
    }
}
