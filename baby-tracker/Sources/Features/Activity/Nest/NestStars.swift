import SwiftUI

/// A few still stars in the night over the sleeping chick.
struct NestStars: View {
    /// Place in the bowl and size, as shares of its width.
    private static let stars: [(x: Double, y: Double, size: Double)] = [
        (0.24, 0.30, 0.06), (0.40, 0.14, 0.04), (0.58, 0.20, 0.07), (0.76, 0.28, 0.045), (0.86, 0.46, 0.035), (0.13, 0.50, 0.035),
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(Self.stars, id: \.x) { star in
                Image(systemName: "sparkle")
                    .resizable()
                    .frame(width: proxy.size.width * star.size, height: proxy.size.width * star.size * 1.25)
                    .position(x: proxy.size.width * star.x, y: proxy.size.height * star.y)
            }
            .foregroundStyle(Theme.Nest.star)
        }
    }
}
