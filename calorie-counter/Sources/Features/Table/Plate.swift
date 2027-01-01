import SwiftUI

/// A white plate from above, with the crumbs of what was eaten today.
struct Plate: View {
    /// The eaten share; crumbs lie only where the donut is gone.
    var crumbs = 0.0

    var body: some View {
        Canvas { context, size in
            let radius = min(size.width, size.height) / 2
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            func disc(_ share: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: center.x - radius * share, y: center.y - radius * share, width: radius * share * 2, height: radius * share * 2))
            }
            var shadow = context
            shadow.addFilter(.shadow(color: Color(hex: 0x4A1F40).opacity(0.18), radius: 7, x: 0, y: 6))
            shadow.fill(disc(0.97), with: .color(Theme.plate))
            context.stroke(disc(0.86), with: .color(Theme.plateRim), lineWidth: 2)
            context.stroke(disc(0.965), with: .color(Theme.line), lineWidth: 3)
            for index in 0..<34 {
                let turn = (Double(index) * 0.618).truncatingRemainder(dividingBy: 1)
                guard turn < crumbs - 0.03, turn > 0.03 else { continue }
                let lane = radius * (0.42 + 0.34 * (Double(index) * 0.414).truncatingRemainder(dividingBy: 1))
                let angle = turn * 2 * .pi - .pi / 2
                let side = 1.6 + 2 * (Double(index) * 0.732).truncatingRemainder(dividingBy: 1)
                context.fill(Path(ellipseIn: CGRect(x: center.x + cos(angle) * lane - side / 2, y: center.y + sin(angle) * lane - side / 2, width: side, height: side * 0.8)),
                             with: .color(Color(hex: index.isMultiple(of: 5) ? 0xFF9DB0 : 0xDE9A4E)))
            }
        }
        .accessibilityHidden(true)
    }
}
