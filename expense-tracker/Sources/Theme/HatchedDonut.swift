import SwiftUI

/// The Insights chart: a ring of shares, each filled with fine diagonal hatching in its colour and
/// edged with a solid line, like a pen-drawn pie. Empty when there is nothing to show.
/// `progress` (0...1) reveals the ring clockwise from the top, so the donut can draw itself in.
struct HatchedDonut: View, Animatable {
    let slices: [DonutSlice]
    var thickness: CGFloat = 44
    var progress: Double = 1

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let total = slices.reduce(0) { $0 + $1.value }
        let track = Theme.track
        let reveal = min(max(progress, 0), 1)
        Canvas { context, size in
            let side = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outer = side / 2
            let inner = outer - thickness
            guard total > 0 else {
                var ring = Path()
                ring.addArc(center: center, radius: outer - thickness / 2, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
                context.stroke(ring, with: .color(track), style: StrokeStyle(lineWidth: thickness))
                return
            }
            let gap = slices.count > 1 ? Angle.degrees(1.5) : .zero
            var start = Angle.degrees(-90)
            let end = Angle.degrees(-90 + 360 * reveal)
            for slice in slices where slice.value > 0 {
                guard start < end else { break }
                let sweep = Angle.degrees(360 * slice.value / total)
                let from = start + gap / 2
                let to = min(start + sweep - gap / 2, end)
                guard to > from else { break }
                var wedge = Path()
                wedge.addArc(center: center, radius: outer, startAngle: from, endAngle: to, clockwise: false)
                wedge.addArc(center: center, radius: inner, startAngle: to, endAngle: from, clockwise: true)
                wedge.closeSubpath()

                context.drawLayer { layer in
                    layer.clip(to: wedge)
                    layer.fill(wedge, with: .color(slice.color.opacity(0.12)))
                    var hatch = Path()
                    var x = -side
                    while x < side * 2 {
                        hatch.move(to: CGPoint(x: x, y: size.height))
                        hatch.addLine(to: CGPoint(x: x + size.height, y: 0))
                        x += 5
                    }
                    layer.stroke(hatch, with: .color(slice.color.opacity(0.75)), lineWidth: 1)
                }
                context.stroke(wedge, with: .color(slice.color), lineWidth: 1.5)
                start += sweep
            }
        }
        .accessibilityHidden(true)
    }
}
