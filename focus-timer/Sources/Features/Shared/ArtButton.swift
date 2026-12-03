import SwiftUI

/// A tappable piece of art (the shop cart, the paint roller, the cog): no chrome, just the drawing.
struct ArtButton: View {
    let art: String
    let size: CGFloat
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(decorative: art)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
