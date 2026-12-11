import SwiftUI

/// Rays behind the level intro, like the reference's burst. Turns slowly unless Reduce Motion is on.
struct Sunburst: View {
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turned = false

    var body: some View {
        GeometryReader { proxy in
            let side = max(proxy.size.width, proxy.size.height) * 1.6
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let rays = 18
                for ray in 0..<rays {
                    let start = Double(ray) / Double(rays) * 2 * .pi
                    let end = start + .pi / Double(rays)
                    var path = Path()
                    path.move(to: center)
                    path.addArc(center: center, radius: side / 2, startAngle: .radians(start), endAngle: .radians(end), clockwise: false)
                    path.closeSubpath()
                    context.fill(path, with: .color(.white.opacity(0.06)))
                }
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            .rotationEffect(.degrees(turned ? 20 : 0))
        }
        .background(RadialGradient(colors: [color, color.opacity(0.35), Theme.background], center: .center, startRadius: 10, endRadius: 520))
        .ignoresSafeArea()
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Motion.drift.repeatForever(autoreverses: false)) { turned = true }
        }
        .accessibilityHidden(true)
    }
}
