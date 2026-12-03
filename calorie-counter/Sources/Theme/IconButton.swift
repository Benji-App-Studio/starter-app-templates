import SwiftUI

/// An icon-only button whose whole 44 pt square (or the size given) takes the tap, not just the glyph.
struct IconButton: View {
    let title: String
    let systemImage: String
    var size: CGFloat = Theme.Size.target
    var background: Color = .clear
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .frame(width: size, height: size)
                .background(background, in: .circle)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }
}
