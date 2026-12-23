import SwiftUI

extension View {
    /// An answer tile: surface fill on a slightly thicker bottom edge, so the row reads as a key you
    /// can press. Selected tiles take the mint edge and a mint wash.
    func tileBackground(isSelected: Bool, radius: CGFloat = Theme.Radius.button) -> some View {
        let edge = isSelected ? Theme.select : Theme.hairline
        // The face is opaque (surface under the wash) so the edge shape behind it only shows below.
        return background {
                RoundedRectangle(cornerRadius: radius)
                    .fill(Theme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius)
                            .fill(isSelected ? Theme.selectTint : .clear)
                    }
            }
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
