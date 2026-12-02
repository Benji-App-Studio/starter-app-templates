import SwiftUI

/// A small tumbler two-thirds full whose height follows the cup size, so a bottle is drawn taller
/// than a small glass. Used on the shelf and in log rows.
struct CupGlyph: View {
    let amountMl: Int
    var size = Theme.Size.cupGlyph

    var body: some View {
        Canvas { context, canvas in
            let shape = Theme.CupShape.self
            let span = Double(CupConfig.largestMl - CupConfig.smallestMl)
            let t = min(1, max(0, Double(amountMl - CupConfig.smallestMl) / span))
            let bodyHeight = canvas.height * (shape.minHeight + shape.extraHeight * t)
            let top = canvas.height - bodyHeight
            let bottom = canvas.height - shape.lineWidth
            let left = canvas.width * shape.rimLeft
            let right = canvas.width * shape.rimRight
            let baseLeft = canvas.width * shape.baseLeft
            let baseRight = canvas.width * shape.baseRight
            let waterTop = top + bodyHeight * shape.emptyShare
            let waterLeft = left + (baseLeft - left) * shape.emptyShare
            let waterRight = right - (right - baseRight) * shape.emptyShare

            var water = Path()
            water.move(to: CGPoint(x: waterLeft, y: waterTop))
            water.addLine(to: CGPoint(x: waterRight, y: waterTop))
            water.addLine(to: CGPoint(x: baseRight, y: bottom))
            water.addLine(to: CGPoint(x: baseLeft, y: bottom))
            water.closeSubpath()

            var cup = Path()
            cup.move(to: CGPoint(x: left, y: top))
            cup.addLine(to: CGPoint(x: right, y: top))
            cup.addLine(to: CGPoint(x: baseRight, y: bottom))
            cup.addLine(to: CGPoint(x: baseLeft, y: bottom))
            cup.closeSubpath()

            context.fill(water, with: .color(Theme.water))
            context.stroke(cup, with: .color(Theme.accent), style: StrokeStyle(lineWidth: shape.lineWidth, lineJoin: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
