import SwiftUI

/// A mat from above: stripes side by side in a plain weave, with a fringe at the two ends. The last
/// stripes can still be on the loom: at `woven` 0.5 the mat is half its length, and the thread runs
/// up and down along its open edge.
struct WovenMat: View, Animatable {
    let stripes: [MatStripe]
    /// 0...1, how much of the length is woven, from the left.
    var woven: Double = 1
    /// The length of the fringe at each end. 0 leaves it out.
    var fringe: CGFloat = 5

    nonisolated var animatableData: Double {
        get { woven }
        set { woven = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let total = stripes.reduce(0) { $0 + $1.weight }
            guard total > 0, size.width > fringe * 2 else { return }
            let length = size.width - fringe * 2
            let edge = length * min(max(woven, 0), 1)
            let cloth = CGRect(x: fringe, y: 0, width: edge, height: size.height)

            var inside = context
            inside.clip(to: Path(cloth))
            var x = fringe
            for stripe in stripes {
                let width = length * stripe.weight / total
                // Half a point over the next one, so no hairline shows between two stripes.
                inside.fill(Path(CGRect(x: x, y: 0, width: width + 0.5, height: size.height)), with: .color(stripe.color))
                x += width
            }
            weave(in: inside, cloth: cloth)
            finishEnds(in: context, size: size, edge: fringe + edge)
        }
        .accessibilityHidden(true)
    }

    /// Light and dark threads, over and under each other.
    private func weave(in context: GraphicsContext, cloth: CGRect) {
        let step: CGFloat = 4
        var over = Path()
        var under = Path()
        var row = 0
        for y in stride(from: 0, to: cloth.height, by: step) {
            for x in stride(from: cloth.minX + (row.isMultiple(of: 2) ? 0 : step), to: cloth.maxX, by: step * 2) {
                over.addRect(CGRect(x: x, y: y + 0.5, width: step - 0.5, height: step - 1.2))
                under.addRect(CGRect(x: x + step, y: y + step - 0.9, width: step, height: 0.9))
            }
            row += 1
        }
        context.fill(over, with: .color(.white.opacity(0.13)))
        context.fill(under, with: .color(.black.opacity(0.13)))
    }

    private func finishEnds(in context: GraphicsContext, size: CGSize, edge: CGFloat) {
        guard let first = stripes.first, let last = stripes.last, fringe > 0 else { return }
        var left = Path()
        var right = Path()
        for y in stride(from: 2.0, to: size.height, by: 4) {
            left.move(to: CGPoint(x: fringe, y: y))
            left.addLine(to: CGPoint(x: 0, y: y + (Int(y) % 8 == 2 ? 0.8 : -0.8)))
            right.move(to: CGPoint(x: size.width - fringe, y: y))
            right.addLine(to: CGPoint(x: size.width, y: y + (Int(y) % 8 == 2 ? -0.8 : 0.8)))
        }
        let style = StrokeStyle(lineWidth: 1.2, lineCap: .round)
        if woven > 0 { context.stroke(left, with: .color(first.color.opacity(0.8)), style: style) }
        if woven >= 1 {
            context.stroke(right, with: .color(last.color.opacity(0.8)), style: style)
        } else if woven > 0 {
            // The open edge: the loose thread goes up and down as the mat grows.
            let passes = Double(size.width) / 9
            let phase = (woven * passes).truncatingRemainder(dividingBy: 2)
            let y = size.height * (phase < 1 ? phase : 2 - phase)
            var thread = Path()
            thread.move(to: CGPoint(x: edge, y: phase < 1 ? 0 : size.height))
            thread.addLine(to: CGPoint(x: edge, y: y))
            context.stroke(thread, with: .color(.white.opacity(0.9)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            context.fill(Path(roundedRect: CGRect(x: edge - 2, y: y - 5, width: 4, height: 10), cornerRadius: 2),
                         with: .color(.white))
        }
    }
}
