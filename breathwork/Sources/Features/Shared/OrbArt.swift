import SwiftUI

/// The orb painting with its dark square faded out by a soft radial mask, so only the glowing disc
/// sits on whatever is behind it.
struct OrbArt: View {
    var size: CGFloat = 210

    var body: some View {
        Image(decorative: "art-orb")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .mask {
                RadialGradient(stops: [.init(color: .white, location: 0.62), .init(color: .clear, location: 1)],
                               center: .center, startRadius: 0, endRadius: size / 2)
            }
            .accessibilityHidden(true)
    }
}
