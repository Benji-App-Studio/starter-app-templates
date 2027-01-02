import SwiftUI

/// The instrument that breathes: a small six-sided concertina, drawn for any width of its bellows.
/// `level` 0 is closed, 1 is a full breath in.
struct Concertina: View, Animatable {
    var level: Double
    var paper: BellowsPaper
    /// While the paper changes: the old one, and how far the new one has run over the folds, 0 to 1.
    var oldPaper: BellowsPaper?
    var change = 1.0
    /// With Reduce Motion the bellows stands still and its folds light up instead.
    var lit: Double?

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(level, change) }
        set { (level, change) = (newValue.first, newValue.second) }
    }

    private static let leather = Color(rgb: 0x2A211D)

    var body: some View {
        Canvas { context, size in
            let shape = BellowsShape(size: size, level: level)
            shadow(shape, in: context)
            for left in [true, false] { strap(shape, left: left, in: context) }
            for panel in 0..<BellowsShape.folds * 2 { draw(panel, shape, in: context) }
            for left in [true, false] { wood(shape, left: left, in: context) }
        }
        .accessibilityHidden(true)
    }

    private func shadow(_ shape: BellowsShape, in context: GraphicsContext) {
        let spot = shape.footprint.insetBy(dx: -shape.footprint.width * 0.04, dy: 0)
        var ground = context
        ground.translateBy(x: spot.midX, y: spot.midY)
        ground.scaleBy(x: 1, y: spot.height / spot.width)
        let radius = spot.width / 2
        ground.fill(Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)),
                    with: .radialGradient(Gradient(colors: [.black.opacity(0.28), .black.opacity(0)]),
                                          center: .zero, startRadius: radius * 0.2, endRadius: radius))
    }

    // MARK: Bellows

    private func draw(_ panel: Int, _ shape: BellowsShape, in context: GraphicsContext) {
        let leansLeft = panel.isMultiple(of: 2)
        let sheet = change >= Double(panel + 1) / Double(BellowsShape.folds * 2) ? paper : (oldPaper ?? paper)
        for facet in 0..<3 {
            let top = BellowsShape.corners[facet], bottom = BellowsShape.corners[facet + 1]
            let corners = [shape.fold(panel, across: top), shape.fold(panel + 1, across: top),
                           shape.fold(panel + 1, across: bottom), shape.fold(panel, across: bottom)]
            let light = (leansLeft ? 0.1 : -0.16) + [0.14, 0, -0.18][facet]
            context.fill(Self.outline(corners), with: .color(Self.leather))
            shade(Self.outline(corners), light * 0.5, in: context)
            let inset = Self.inset(corners, along: 0.13, across: facet == 1 ? 0.05 : 0.12)
            let quad = Self.outline(inset)
            context.fill(quad, with: .color(sheet.ground))
            if facet == 1 {
                var print = context
                print.concatenate(CGAffineTransform(a: inset[1].x - inset[0].x, b: inset[1].y - inset[0].y,
                                                    c: inset[3].x - inset[0].x, d: inset[3].y - inset[0].y,
                                                    tx: inset[0].x, ty: inset[0].y))
                print.fill(sheet.motif(panel), with: .color(sheet.print))
            } else {
                let line = Self.outline(Self.inset(corners, along: 0.3, across: 0.3))
                context.stroke(line, with: .color(sheet.print.opacity(0.75)), lineWidth: shape.end * 0.035)
            }
            shade(quad, light, in: context)
            if let lit, lit > (Double(panel) + 0.5) / Double(BellowsShape.folds * 2) {
                context.fill(quad, with: .color(.white.opacity(0.4)))
            }
        }
    }

    private func shade(_ path: Path, _ light: Double, in context: GraphicsContext) {
        context.fill(path, with: .color(light > 0 ? .white.opacity(light) : .black.opacity(-light)))
    }

    // MARK: Ends

    private func wood(_ shape: BellowsShape, left: Bool, in context: GraphicsContext) {
        let walnut = Color(rgb: 0x7A4A2C)
        for facet in 0..<3 {
            let top = BellowsShape.corners[facet], bottom = BellowsShape.corners[facet + 1]
            func quad(_ from: Double, _ to: Double) -> Path {
                Self.outline([shape.wood(left: left, out: from, across: top * 1.03), shape.wood(left: left, out: to, across: top * 1.03),
                              shape.wood(left: left, out: to, across: bottom * 1.03), shape.wood(left: left, out: from, across: bottom * 1.03)])
            }
            let light = [0.2, 0.02, -0.26][facet]
            context.fill(quad(0, 1), with: .color(walnut))
            for line in 0..<4 {
                let y = top + (bottom - top) * (0.2 + Double(line) * 0.2)
                var grain = Path()
                grain.move(to: shape.wood(left: left, out: 0.16, across: y))
                grain.addQuadCurve(to: shape.wood(left: left, out: 0.86, across: y + 0.02),
                                   control: shape.wood(left: left, out: 0.5, across: y - 0.05))
                context.stroke(grain, with: .color(Color(rgb: 0x4E2C18).opacity(0.45)), lineWidth: shape.end * 0.03)
            }
            shade(quad(0, 1), light, in: context)
            for (from, to) in [(0.0, 0.12), (0.88, 1.0)] {
                context.fill(quad(from, to), with: .color(Color(rgb: 0xCFA24B)))
                shade(quad(from, to), light * 1.3, in: context)
            }
        }
        buttons(shape, left: left, in: context)
    }

    private func buttons(_ shape: BellowsShape, left: Bool, in context: GraphicsContext) {
        for spot in [-0.36, -0.12, 0.12, 0.36] {
            let base = shape.wood(left: left, out: 1, across: spot), tip = shape.wood(left: left, out: 1.26, across: spot)
            var stem = Path()
            stem.move(to: base)
            stem.addLine(to: tip)
            context.stroke(stem, with: .color(Color(rgb: 0xA67C2F)), style: StrokeStyle(lineWidth: shape.end * 0.24, lineCap: .round))
            context.stroke(stem.offsetBy(dx: 0, dy: -shape.end * 0.04), with: .color(Color(rgb: 0xF1D58D)),
                           style: StrokeStyle(lineWidth: shape.end * 0.09, lineCap: .round))
        }
    }

    private func strap(_ shape: BellowsShape, left: Bool, in context: GraphicsContext) {
        var band = Path()
        band.move(to: shape.wood(left: left, out: 0.9, across: -0.66))
        band.addCurve(to: shape.wood(left: left, out: 0.9, across: 0.66),
                      control1: shape.wood(left: left, out: 2.1, across: -0.6),
                      control2: shape.wood(left: left, out: 2.1, across: 0.6))
        context.stroke(band, with: .color(Color(rgb: 0x9A6B47)), style: StrokeStyle(lineWidth: shape.end * 0.2, lineCap: .round))
        context.stroke(band, with: .color(Color(rgb: 0xE2C6A4).opacity(0.8)),
                       style: StrokeStyle(lineWidth: shape.end * 0.03, dash: [shape.end * 0.1, shape.end * 0.08]))
    }

    // MARK: Small maths

    private static func outline(_ points: [CGPoint]) -> Path {
        Path { path in
            path.addLines(points)
            path.closeSubpath()
        }
    }

    private static func mix(_ a: CGPoint, _ b: CGPoint, _ part: Double) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * part, y: a.y + (b.y - a.y) * part)
    }

    private static func inset(_ c: [CGPoint], along: Double, across: Double) -> [CGPoint] {
        func spot(_ x: Double, _ y: Double) -> CGPoint { mix(mix(c[0], c[1], x), mix(c[3], c[2], x), y) }
        return [spot(along, across), spot(1 - along, across), spot(1 - along, 1 - across), spot(along, 1 - across)]
    }
}
