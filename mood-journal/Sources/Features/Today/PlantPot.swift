import SwiftUI

/// The pot and the soil the plant grows from.
struct PlantPot: View {
    var body: some View {
        Canvas { context, size in
            let s = size.width / PlantMetrics.box
            let soil = PlantMetrics.soil
            context.fill(Path(ellipseIn: CGRect(x: soil.minX * s, y: soil.minY * s, width: soil.width * s, height: soil.height * s)), with: .color(Theme.soil))
            let top = PlantMetrics.potTop
            let bottom = PlantMetrics.potBottomY
            let lift = PlantMetrics.potCornerLift
            let outer = PlantMetrics.potBottomInset.outer
            let inner = PlantMetrics.potBottomInset.inner
            let box = PlantMetrics.box
            var pot = Path()
            pot.move(to: CGPoint(x: top.left.x * s, y: top.left.y * s))
            pot.addLine(to: CGPoint(x: top.right.x * s, y: top.right.y * s))
            pot.addLine(to: CGPoint(x: (box - outer) * s, y: (bottom - lift) * s))
            pot.addQuadCurve(to: CGPoint(x: (box - inner) * s, y: bottom * s), control: CGPoint(x: (box - outer - 0.6) * s, y: bottom * s))
            pot.addLine(to: CGPoint(x: inner * s, y: bottom * s))
            pot.addQuadCurve(to: CGPoint(x: outer * s, y: (bottom - lift) * s), control: CGPoint(x: (outer + 0.6) * s, y: bottom * s))
            pot.closeSubpath()
            context.fill(pot, with: .color(Theme.pot))
            let rim = PlantMetrics.rim
            context.fill(
                Path(roundedRect: CGRect(x: rim.minX * s, y: rim.minY * s, width: rim.width * s, height: rim.height * s), cornerRadius: PlantMetrics.rimRadius * s),
                with: .color(Theme.potRim)
            )
        }
    }
}
