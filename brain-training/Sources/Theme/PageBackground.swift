import SwiftUI

/// The page behind every screen: the page colour with a quiet field of stars in dark mode and a
/// few warm specks in light mode, plus a soft glow at the top. The stars sit still (no twinkle),
/// so there is nothing to turn off for Reduce Motion.
struct PageBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    /// Fixed star positions (x, y as fractions of the page, size in points, brightness), so the
    /// sky is the same on every screen and every launch.
    private static let stars: [(x: CGFloat, y: CGFloat, size: CGFloat, alpha: Double)] = {
        var generator = SeededGenerator(seed: 0xB417)
        return (0..<70).map { _ in
            (CGFloat.random(in: 0...1, using: &generator),
             CGFloat.random(in: 0...1, using: &generator),
             CGFloat.random(in: 1...2.6, using: &generator),
             Double.random(in: 0.18...0.6, using: &generator))
        }
    }()

    var body: some View {
        ZStack {
            Theme.background
            RadialGradient(colors: [Theme.glow, .clear], center: .top, startRadius: 0, endRadius: 420)
            Canvas { context, size in
                let tint: Color = colorScheme == .dark ? .white : Theme.accent
                let scale = colorScheme == .dark ? 1.0 : 0.35
                for star in Self.stars {
                    let rect = CGRect(x: star.x * size.width, y: star.y * size.height,
                                      width: star.size, height: star.size)
                    context.fill(Path(ellipseIn: rect), with: .color(tint.opacity(star.alpha * scale)))
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension View {
    /// The star-field page behind a whole screen.
    func pageBackground() -> some View {
        background { PageBackground() }
    }

    /// A pinned bottom bar: the page colour, fading in over its top edge so the stars and the
    /// scrolled content slip under it without a hard line.
    func bottomBarBackground() -> some View {
        background {
            Theme.background
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3)],
                                     startPoint: .top, endPoint: .bottom))
                .ignoresSafeArea(edges: .bottom)
        }
    }
}
