import SwiftUI

extension View {
    /// An answer tile: surface fill on a slightly thicker bottom edge, so the row reads as a key you
    /// can press. Selected tiles take the mint edge and a mint wash.
    func tileBackground(isSelected: Bool, radius: CGFloat = Theme.Radius.button) -> some View {
        let edge = isSelected ? Theme.select : Theme.hairline
        return background(isSelected ? Theme.selectTint : Theme.surface, in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(edge, lineWidth: isSelected ? Theme.Size.selectBorder : Theme.Line.hairline)
            }
            .padding(.bottom, Theme.Size.tileLip)
            .background(alignment: .bottom) {
                RoundedRectangle(cornerRadius: radius)
                    .fill(edge)
            }
    }
}
