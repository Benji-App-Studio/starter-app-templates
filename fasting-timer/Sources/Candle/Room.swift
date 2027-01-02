import SwiftUI

/// The wall of the kitchen on a clear morning, with the light of a window on it.
struct Room: View {
    /// The sun on the wall, 0 in the evening.
    let sun: Double

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
                Gradient(colors: [Color(hex: 0xD7E6F4), Color(hex: 0xEAF2F9), Color(hex: 0xF6F8FA)]),
                startPoint: .zero, endPoint: CGPoint(x: size.width * 0.3, y: size.height * 0.72)))
            context.addFilter(.blur(radius: 5))
            // Four panes, leaning with the low sun.
            let pane = CGSize(width: size.width * 0.19, height: size.height * 0.115)
            let origin = CGPoint(x: size.width * 0.50, y: size.height * 0.20)
            for row in 0..<3 {
                for column in 0..<2 {
                    let x = origin.x + CGFloat(column) * (pane.width + 11) - CGFloat(row) * pane.height * 0.16
                    let y = origin.y + CGFloat(row) * (pane.height + 11) + CGFloat(column) * pane.width * 0.2
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: y))
                    path.addLine(to: CGPoint(x: x + pane.width, y: y + pane.width * 0.2))
                    path.addLine(to: CGPoint(x: x + pane.width - pane.height * 0.16, y: y + pane.width * 0.2 + pane.height))
                    path.addLine(to: CGPoint(x: x - pane.height * 0.16, y: y + pane.height))
                    path.closeSubpath()
                    context.fill(path, with: .color(.white.opacity(0.62 * sun)))
                }
            }
        }
    }
}
