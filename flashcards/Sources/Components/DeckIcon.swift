import SwiftUI

/// A deck's box front, small, for rows and menus.
struct DeckIcon: View {
    let cover: DeckCover
    var size: CGFloat = Theme.Size.rowIcon

    var body: some View {
        Image(cover.art)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size * 1.2)
            .clipShape(.rect(cornerRadius: size * 0.16))
            .overlay { RoundedRectangle(cornerRadius: size * 0.16).strokeBorder(.black.opacity(0.08)) }
            .accessibilityHidden(true)
    }
}
