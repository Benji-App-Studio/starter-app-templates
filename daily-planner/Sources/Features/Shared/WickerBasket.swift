import SwiftUI

/// The basket, woven in code, with the cloths that lie in it looking over the edge.
struct WickerBasket: View {
    let colors: [TaskColor]

    var body: some View {
        Canvas { context, size in
            let width = size.width, height = size.height
            let rim = height * 0.46
            for (index, color) in colors.prefix(5).enumerated() {
                let share = width * 0.68 / CGFloat(min(colors.count, 5))
                let x = width * 0.16 + share * CGFloat(index)
                let top = rim - height * (index.isMultiple(of: 2) ? 0.3 : 0.2)
                var cloth = Path()
                cloth.move(to: CGPoint(x: x - 4, y: rim + 8))
                cloth.addCurve(to: CGPoint(x: x + share + 4, y: rim + 8),
                               control1: CGPoint(x: x + share * 0.1, y: top - height * 0.1),
                               control2: CGPoint(x: x + share * 0.9, y: top - height * 0.02))
                context.fill(cloth, with: .color(color.cloth))
                context.stroke(cloth, with: .color(color.thread), lineWidth: 2)
            }
            var body = Path()
            body.move(to: CGPoint(x: width * 0.09, y: rim))
            body.addLine(to: CGPoint(x: width * 0.91, y: rim))
            body.addLine(to: CGPoint(x: width * 0.82, y: height - 10))
            body.addQuadCurve(to: CGPoint(x: width * 0.76, y: height - 2), control: CGPoint(x: width * 0.81, y: height - 2))
            body.addLine(to: CGPoint(x: width * 0.24, y: height - 2))
            body.addQuadCurve(to: CGPoint(x: width * 0.18, y: height - 10), control: CGPoint(x: width * 0.19, y: height - 2))
            body.closeSubpath()
            context.fill(body, with: .color(Theme.wood))
            var inside = context
            inside.clip(to: body)
            let rows = 8, step = (height - rim) / CGFloat(rows)
            for row in 0..<rows {
                var x = width * 0.06 + (row.isMultiple(of: 2) ? 0 : 8)
                while x < width * 0.94 {
                    let rect = CGRect(x: x, y: rim + step * CGFloat(row) + 1, width: 13, height: step - 2)
                    inside.fill(Path(roundedRect: rect, cornerRadius: 5), with: .color(Theme.rope.opacity(0.5)))
                    inside.stroke(Path(roundedRect: rect, cornerRadius: 5), with: .color(Theme.woodEdge.opacity(0.4)), lineWidth: 1)
                    x += 16
                }
            }
            let band = Path(roundedRect: CGRect(x: width * 0.06, y: rim - 7, width: width * 0.88, height: 15), cornerRadius: 7)
            context.fill(band, with: .color(Theme.wood))
            context.stroke(band, with: .color(Theme.woodEdge), lineWidth: 1.5)
        }
        .accessibilityHidden(true)
    }
}
