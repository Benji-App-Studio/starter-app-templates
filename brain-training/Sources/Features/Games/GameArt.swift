import SwiftUI

/// A game's tile art on a rounded square in its skill colour.
struct GameArt: View {
    let game: GameKind
    var size: CGFloat = Theme.Size.tileArt

    var body: some View {
        Image(game.artName)
            .resizable()
            .scaledToFit()
            .padding(size * 0.08)
            .frame(width: size, height: size)
            .background(game.category.soft, in: .rect(cornerRadius: size * 0.28))
            .accessibilityHidden(true)
    }
}
