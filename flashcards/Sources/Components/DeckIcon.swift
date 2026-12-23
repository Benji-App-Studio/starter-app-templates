import SwiftUI

/// A deck's picture: the clay art for starter decks, the emoji for decks the person made.
struct DeckIcon: View {
    let emoji: String
    let art: String?
    var size: CGFloat = Theme.Size.rowIcon

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28)
                .fill(Theme.accentSoft)
            if let art {
                Image(art)
                    .resizable()
                    .scaledToFit()
                    .padding(size * 0.1)
            } else {
                Text(emoji)
                    .font(.system(size: size * 0.5))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

extension DeckIcon {
    init(deck: Deck, size: CGFloat = Theme.Size.rowIcon) {
        self.init(emoji: deck.emoji, art: deck.artName, size: size)
    }
}
