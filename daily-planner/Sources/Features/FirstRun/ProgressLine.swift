import SwiftUI

/// The way through the first run: a cloth is pegged on for each page that is done.
struct ProgressLine: View, Animatable {
    let done: Int
    let of: Int
    var travel: CGFloat

    var animatableData: CGFloat {
        get { travel }
        set { travel = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let curve = RopeCurve(from: 9, to: size.width - 9, y: 14, sag: 5)
            context.rope(curve.path(), travel: travel)
            context.pulley(at: CGPoint(x: 9, y: 14), turn: Angle(radians: travel / 9))
            context.pulley(at: CGPoint(x: size.width - 9, y: 14), turn: Angle(radians: travel / 9))
            let colors = TaskColor.allCases
            for index in 0..<of {
                let x = 9 + (size.width - 18) * (CGFloat(index) + 0.5) / CGFloat(of)
                let y = curve.height(at: x)
                guard index < done else {
                    context.fill(Path(ellipseIn: CGRect(x: x - 3, y: y + 4, width: 6, height: 6)), with: .color(Theme.ropeEdge.opacity(0.6)))
                    continue
                }
                let rect = CGRect(x: x - 13, y: y + 1, width: 26, height: 21)
                context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(colors[index % colors.count].cloth))
                context.fill(Path(roundedRect: CGRect(x: rect.minX, y: rect.maxY - 5, width: rect.width, height: 5), cornerRadius: 2),
                             with: .color(colors[index % colors.count].thread))
                for side in [-8.0, 8.0] {
                    context.fill(Path(roundedRect: CGRect(x: x + side - 1.5, y: y - 4, width: 3, height: 9), cornerRadius: 1.5), with: .color(Theme.woodEdge))
                }
            }
        }
        .frame(height: 44)
        .accessibilityElement()
        .accessibilityLabel("Step \(done) of \(of)")
    }
}
