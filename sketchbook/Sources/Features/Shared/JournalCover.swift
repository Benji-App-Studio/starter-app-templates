import SwiftUI

/// A closed journal: cover art, a cloth band down the spine and a hint of page edges.
/// Private journals show a frosted cover with a lock until unlocked.
struct JournalCover: View {
    let coverID: String
    let band: UInt32
    var isLocked = false
    var width: CGFloat = Theme.Size.coverWidth

    var body: some View {
        let height = width * 4 / 3
        ZStack(alignment: .leading) {
            Image(decorative: coverID)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .blur(radius: isLocked ? 14 : 0)
            Rectangle()
                .fill(Color(hex: band))
                .frame(width: width * 0.075)
                .overlay(alignment: .trailing) {
                    Rectangle().fill(.black.opacity(0.18)).frame(width: 1)
                }
            if isLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: width * 0.16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: width, height: height)
                    .background(.black.opacity(0.25))
            }
        }
        .frame(width: width, height: height)
        .clipShape(.rect(cornerRadii: RectangleCornerRadii(topLeading: 3, bottomLeading: 3, bottomTrailing: Theme.Radius.cover, topTrailing: Theme.Radius.cover)))
        .background(alignment: .trailing) {
            // Page edges peeking out at the fore-edge.
            RoundedRectangle(cornerRadius: Theme.Radius.cover)
                .fill(Theme.paper)
                .frame(width: width, height: height - 8)
                .offset(x: 4)
        }
        .shadow(color: .black.opacity(0.28), radius: 12, x: 2, y: 8)
        .accessibilityHidden(true)
    }
}
