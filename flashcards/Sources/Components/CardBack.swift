import SwiftUI

/// The back of Recallo's own cards: a violet panel with a woven lattice inside a paper border, as on a
/// deck of playing cards. Used where cards cover the screen and where a card waits face down.
struct CardBack: View {
    var cornerRadius: CGFloat = Theme.Radius.flashcard
    /// Scales the border and the lattice with the card.
    var scale: CGFloat = 1

    var body: some View {
        let border = 9 * scale
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Theme.paper)
            .overlay {
                Canvas { context, size in
                    let step = 22 * scale
                    var lattice = Path()
                    var start = -size.height
                    while start < size.width {
                        lattice.move(to: CGPoint(x: start, y: 0))
                        lattice.addLine(to: CGPoint(x: start + size.height, y: size.height))
                        lattice.move(to: CGPoint(x: start + size.height, y: 0))
                        lattice.addLine(to: CGPoint(x: start, y: size.height))
                        start += step
                    }
                    context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.cardBack))
                    context.stroke(lattice, with: .color(.white.opacity(0.2)), lineWidth: 1.6 * scale)
                    let inset = 9 * scale
                    let frame = CGRect(origin: .zero, size: size).insetBy(dx: inset, dy: inset)
                    context.stroke(Path(roundedRect: frame, cornerRadius: max(2, cornerRadius - border - inset)),
                                   with: .color(.white.opacity(0.55)), lineWidth: 1.6 * scale)
                }
                .clipShape(.rect(cornerRadius: max(2, cornerRadius - border)))
                .padding(border)
            }
            .overlay { RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(.black.opacity(0.08)) }
            .accessibilityHidden(true)
    }
}
