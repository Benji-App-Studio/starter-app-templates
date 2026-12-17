import SwiftUI

/// A list item's picture: its illustration when it is a built-in item, or the symbol the person
/// chose when they added it themselves. Pictures are decorative; the item's name is always beside.
struct ItemArt: View {
    let art: String?
    let symbol: String
    let size: CGFloat
    var tint: Color = Theme.muted

    init(art: String?, symbol: String, size: CGFloat, tint: Color = Theme.muted) {
        self.art = art
        self.symbol = symbol
        self.size = size
        self.tint = tint
    }

    /// The picture for a list item or a copy of one in a record.
    init(uid: String, symbol: String, size: CGFloat, tint: Color = Theme.muted) {
        self.init(art: ItemCatalog.art(for: uid), symbol: symbol, size: size, tint: tint)
    }

    var body: some View {
        Group {
            if let art {
                Image(decorative: art)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: symbol)
                    .resizable()
                    .scaledToFit()
                    .fontWeight(.medium)
                    .foregroundStyle(tint)
                    .padding(size * 0.12)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
