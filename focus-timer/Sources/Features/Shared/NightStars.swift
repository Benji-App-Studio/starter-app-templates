import SwiftUI

/// Small still stars over the upper sky while the room is dark. The same sky every night.
struct NightStars: View {
    private static let count = 46

    var body: some View {
        Canvas { context, size in
            for index in 0..<Self.count {
                // Spread by two irrational steps: even, without rows.
                let x = (Double(index) * 0.618_034).truncatingRemainder(dividingBy: 1) * size.width
                let y = (Double(index) * 0.754_878).truncatingRemainder(dividingBy: 1) * size.height * 0.62
                let side = 1.6 + Double(index % 4) * 0.7
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: side, height: side)),
                    with: .color(Theme.star.opacity(0.35 + Double(index % 3) * 0.22))
                )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
