import SwiftUI

/// A slanted band of light that runs once over whatever it is masked with.
struct ShineBand: View {
    let isRunning: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            LinearGradient(colors: [.clear, .white.opacity(Theme.Opacity.pressed), .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: width * 0.45, height: proxy.size.height * 1.6)
                .rotationEffect(.degrees(20))
                .position(x: isRunning ? width * 1.6 : -width * 0.6, y: proxy.size.height / 2)
                .animation(Motion.shine, value: isRunning)
        }
        .opacity(reduceMotion ? 0 : 1)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
