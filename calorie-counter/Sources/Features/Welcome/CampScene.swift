import SwiftUI

/// Rolling hills and a tent under a soft sky, drawn in code behind the goal reveal.
struct CampScene: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            var back = Path()
            back.move(to: CGPoint(x: 0, y: h * 0.62))
            back.addQuadCurve(to: CGPoint(x: w, y: h * 0.58), control: CGPoint(x: w * 0.5, y: h * 0.42))
            back.addLine(to: CGPoint(x: w, y: h))
            back.addLine(to: CGPoint(x: 0, y: h))
            context.fill(back, with: .color(Theme.leaf.opacity(0.35)))
            var front = Path()
            front.move(to: CGPoint(x: 0, y: h * 0.78))
            front.addQuadCurve(to: CGPoint(x: w, y: h * 0.74), control: CGPoint(x: w * 0.3, y: h * 0.6))
            front.addLine(to: CGPoint(x: w, y: h))
            front.addLine(to: CGPoint(x: 0, y: h))
            context.fill(front, with: .color(Theme.leaf.opacity(0.6)))
            var tent = Path()
            tent.move(to: CGPoint(x: w * 0.68, y: h * 0.7))
            tent.addLine(to: CGPoint(x: w * 0.78, y: h * 0.55))
            tent.addLine(to: CGPoint(x: w * 0.88, y: h * 0.7))
            tent.closeSubpath()
            context.fill(tent, with: .color(Theme.accent))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.12, width: 44, height: 44)), with: .color(Theme.sunny.opacity(0.8)))
        }
        .accessibilityHidden(true)
    }
}
