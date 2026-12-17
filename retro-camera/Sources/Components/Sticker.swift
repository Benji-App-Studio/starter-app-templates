import SwiftUI

/// A scrapbook sticker cut out of paper (Sume): tape, a star, a stamp, a ticket.
struct Sticker: View {
    enum Kind: String {
        case tapeCream = "sticker-tape-cream"
        case tapeTomato = "sticker-tape-tomato"
        case star = "sticker-star"
        case stamp = "sticker-stamp"
        case ticket = "sticker-ticket"
    }

    let kind: Kind
    let width: CGFloat
    var angle: Double = 0

    var body: some View {
        Image(decorative: kind.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .rotationEffect(.degrees(angle))
            .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
            .accessibilityHidden(true)
    }
}
