import SwiftUI

/// The app's mark: six petals in six paints around a pale centre, outlined in ink.
struct BloomMark: View {
    var size: CGFloat = 56

    private let petals: [UInt32] = [0xE4572E, 0xF2B632, 0x5FA85A, 0x23A6A0, 0x3D6FD6, 0xC7408F]

    var body: some View {
        ZStack {
            ForEach(petals.indices, id: \.self) { index in
                Capsule()
                    .fill(Color(hex: petals[index]))
                    .overlay { Capsule().strokeBorder(Theme.paperInk, lineWidth: size * 0.035) }
                    .frame(width: size * 0.3, height: size * 0.46)
                    .offset(y: -size * 0.25)
                    .rotationEffect(.degrees(Double(index) * 60))
            }
            Circle()
                .fill(Color(hex: 0xFFF3D6))
                .overlay { Circle().strokeBorder(Theme.paperInk, lineWidth: size * 0.035) }
                .frame(width: size * 0.24, height: size * 0.24)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
