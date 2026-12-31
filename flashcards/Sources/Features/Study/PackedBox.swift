import SwiftUI

/// A deck's box being filled: cards drop in from above one by one, then a paper band is pulled around it.
struct PackedBox: View {
    let cover: DeckCover
    let title: String
    let width: CGFloat
    let isPacked: Bool
    let isBanded: Bool
    /// The word printed on the paper band.
    var band = "Done"

    var body: some View {
        DeckBox(cover: cover, title: title, width: width, standing: 3, lift: isPacked ? 0 : 1)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Theme.paper)
                    .overlay {
                        Text(band)
                            .font(Theme.Typeface.cover(width * 0.13))
                            .foregroundStyle(Theme.onPaper)
                            .fixedSize()
                    }
                    .frame(width: width * 1.03, height: width * 0.2)
                    .clipShape(.rect(cornerRadius: 2))
                    .mask(alignment: .leading) { Rectangle().frame(width: isBanded ? width * 1.03 : 0) }
                    .shadow(color: .black.opacity(isBanded ? 0.18 : 0), radius: 3, y: 2)
                    .padding(.bottom, width * 0.47)
            }
            .accessibilityHidden(true)
    }
}
