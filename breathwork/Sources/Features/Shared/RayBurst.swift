import SwiftUI

/// Thin rays of light fanning out behind a glowing object. Drawn once, never animated.
struct RayBurst: View {
    var rays = 28
    var color: Color = .white

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outer = min(size.width, size.height) / 2
            for index in 0..<rays {
                let angle = Double(index) / Double(rays) * 2 * .pi
                let length = outer * (index.isMultiple(of: 2) ? 1 : 0.72)
                let inner = outer * 0.38
                var path = Path()
                path.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
                path.addLine(to: CGPoint(x: center.x + cos(angle) * length, y: center.y + sin(angle) * length))
                context.stroke(path, with: .linearGradient(
                    Gradient(colors: [color.opacity(0.35), color.opacity(0)]),
                    startPoint: center,
                    endPoint: CGPoint(x: center.x + cos(angle) * length, y: center.y + sin(angle) * length)),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
            }
        }
        .accessibilityHidden(true)
    }
}
