import SwiftUI

/// The part of the plant that grows: stem, leaves, bud or flowers for a stage.
struct PlantGrowth: View {
    let stage: GrowthStage

    var body: some View {
        Canvas { context, size in
            let s = size.width / PlantMetrics.box
            let level = stage.rawValue
            let top = PlantMetrics.stemTop[level]
            let base = PlantMetrics.stemBase

            if stage == .seed {
                context.fill(Path(ellipseIn: scaled(PlantMetrics.seed, s)), with: .color(Theme.leafShade))
                return
            }

            var stem = Path()
            stem.move(to: CGPoint(x: base.x * s, y: base.y * s))
            stem.addCurve(
                to: CGPoint(x: base.x * s, y: top * s),
                control1: CGPoint(x: (base.x - 3) * s, y: (base.y - (base.y - top) * 0.4) * s),
                control2: CGPoint(x: (base.x + 3) * s, y: (base.y - (base.y - top) * 0.7) * s)
            )
            context.stroke(stem, with: .color(Theme.leafShade), style: StrokeStyle(lineWidth: PlantMetrics.stemWidth * s, lineCap: .round))

            let leaves: [(PlantLeaf, Color)] = stage == .sprout
                ? [
                    (PlantLeaf(origin: CGPoint(x: 50, y: 60), angle: -155, length: 11), Theme.leaf),
                    (PlantLeaf(origin: CGPoint(x: 50, y: 60), angle: -25, length: 11), Theme.leaf),
                ]
                : [
                    (PlantLeaf(origin: CGPoint(x: 50, y: 62), angle: -160, length: 14), Theme.leaf),
                    (PlantLeaf(origin: CGPoint(x: 50, y: 58), angle: -22, length: 14), Theme.leaf),
                    (PlantLeaf(origin: CGPoint(x: 50, y: 50), angle: -150, length: 10), Theme.leafShade),
                ]
            for (leaf, color) in leaves {
                context.fill(leaf.path(scale: s), with: .color(color))
            }

            if stage == .bud {
                context.fill(Path(ellipseIn: scaled(PlantMetrics.bud, s)), with: .color(Theme.accent))
            }
            if stage >= .bloom {
                flower(in: context, at: CGPoint(x: 50, y: top - 2), radius: PlantMetrics.flowerRadius, petal: Theme.accent, scale: s)
            }
            if stage == .garden {
                branch(in: context, to: [CGPoint(x: 58, y: 54), CGPoint(x: 64, y: 50), CGPoint(x: 68, y: 42)], from: CGPoint(x: 50, y: 56), scale: s)
                context.fill(PlantLeaf(origin: CGPoint(x: 58, y: 53), angle: -70, length: 9).path(scale: s), with: .color(Theme.leaf))
                flower(in: context, at: CGPoint(x: 69, y: 39), radius: PlantMetrics.smallFlowerRadius, petal: Theme.mood(.great), scale: s)
                branch(in: context, to: [CGPoint(x: 44, y: 58), CGPoint(x: 38, y: 54), CGPoint(x: 34, y: 47)], from: CGPoint(x: 50, y: 60), scale: s)
                context.fill(Path(ellipseIn: scaled(CGRect(x: 29.5, y: 39.5, width: 7, height: 9), s)), with: .color(Theme.mood(.awful)))
            }
        }
    }

    private func scaled(_ rect: CGRect, _ s: CGFloat) -> CGRect {
        CGRect(x: rect.minX * s, y: rect.minY * s, width: rect.width * s, height: rect.height * s)
    }

    private func branch(in context: GraphicsContext, to points: [CGPoint], from start: CGPoint, scale s: CGFloat) {
        var path = Path()
        path.move(to: CGPoint(x: start.x * s, y: start.y * s))
        path.addCurve(
            to: CGPoint(x: points[2].x * s, y: points[2].y * s),
            control1: CGPoint(x: points[0].x * s, y: points[0].y * s),
            control2: CGPoint(x: points[1].x * s, y: points[1].y * s)
        )
        context.stroke(path, with: .color(Theme.leafShade), style: StrokeStyle(lineWidth: PlantMetrics.branchWidth * s, lineCap: .round))
    }

    private func flower(in context: GraphicsContext, at center: CGPoint, radius: CGFloat, petal: Color, scale s: CGFloat) {
        for degrees in stride(from: 0.0, to: 360, by: 72) {
            let angle = (degrees - 90) * .pi / 180
            let petalCenter = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            context.fill(Path(ellipseIn: scaled(CGRect(x: petalCenter.x - radius, y: petalCenter.y - radius, width: radius * 2, height: radius * 2), s)), with: .color(petal))
        }
        let heart = radius * 0.72
        context.fill(Path(ellipseIn: scaled(CGRect(x: center.x - heart, y: center.y - heart, width: heart * 2, height: heart * 2), s)), with: .color(Theme.mood(.good)))
    }
}
