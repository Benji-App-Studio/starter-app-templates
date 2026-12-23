import SwiftUI

/// The night sky behind onboarding, the paywall and the tour: navy into violet, with a scatter of
/// small stars. Fixed positions, so nothing twinkles or moves.
struct NightBackdrop: View {
    /// Unit positions and sizes; the same sky on every page so moving between pages feels still.
    private static let stars: [(x: Double, y: Double, size: Double)] = (0..<46).map { index in
        let seed = Double(index)
        let x = (sin(seed * 12.9898) * 43_758.5453).truncatingRemainder(dividingBy: 1)
        let y = (sin(seed * 78.233) * 12_345.6789).truncatingRemainder(dividingBy: 1)
        return (abs(x), abs(y) * 0.7, 1 + (seed.truncatingRemainder(dividingBy: 3)))
    }

    var body: some View {
        // Flat over the lower quarter, so the pinned footer's solid fade meets the sky without a seam.
        LinearGradient(stops: [.init(color: Theme.skyTop, location: 0), .init(color: Theme.skyBottom, location: 0.72)], startPoint: .top, endPoint: .bottom)
            .overlay {
                Canvas { context, size in
                    for star in Self.stars {
                        let rect = CGRect(x: star.x * size.width, y: star.y * size.height, width: star.size, height: star.size)
                        context.fill(Path(ellipseIn: rect), with: .color(Theme.onSky.opacity(0.55)))
                    }
                }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}
