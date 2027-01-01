import SwiftUI

/// Everything that decides how the donut looks. Each part is a number, so it can move.
nonisolated struct DonutLook: Equatable, Sendable {
    /// The share of the ring that is gone, clockwise from the top, 0...1.
    var eaten = 0.0
    /// How far the icing has run around the ring, 0...1.
    var icing = 1.0
    /// The share of the sprinkles that lie on the icing, 0...1.
    var sprinkles = 1.0
    /// 0 raw dough, 1 golden.
    var baked = 1.0
    /// How the sprinkles are shared between carbs, protein and fat.
    var mix = SprinkleMix()
}

/// Shares of the three macros in the day's calories. They color the sprinkles.
nonisolated struct SprinkleMix: Equatable, Sendable {
    var carbs = 0.45
    var protein = 0.25
    var fat = 0.3
}

/// Draws the donut: a ring of dough, a wavy coat of icing, sprinkles, and real bite marks where it was eaten.
nonisolated enum DonutArt {
    /// The hole as a share of the whole.
    static let hole = 0.47

    private static let line = Color(hex: 0x4A1F40)
    private static let raw = Color(hex: 0xF7E3BF)
    private static let golden = Color(hex: 0xE8A456)
    private static let goldenShade = Color(hex: 0xCF8439)
    private static let crumb = Color(hex: 0xFFE9BF)
    private static let pink = Color(hex: 0xFF9DB0)
    private static let pinkShade = Color(hex: 0xF27F97)
    static let carbs = Color(hex: 0xFFD25A)
    static let protein = Color(hex: 0xC2325F)
    static let fat = Color(hex: 0x49B8A8)

    /// `detail` off leaves the sprinkles and shine out, for the small donuts of the week.
    static func draw(_ look: DonutLook, in context: GraphicsContext, size: CGSize, detail: Bool = true) {
        let radius = min(size.width, size.height) / 2
        guard radius > 2, look.eaten < 0.995 else { return }
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let width = detail ? max(1.6, radius * 0.026) : max(1.2, radius * 0.07)
        let ring = Path(ellipseIn: square(center, radius - width / 2))
            .subtracting(Path(ellipseIn: square(center, radius * hole)))
        let left = look.eaten > 0.002 ? ring.subtracting(gone(look.eaten, center, radius, depth: 1)) : ring
        // The icing and the crust stop a little before the bite, so the soft inside shows.
        let coat = look.eaten > 0.002 ? ring.subtracting(gone(look.eaten, center, radius, depth: 1.45)) : ring

        if detail {
            var shadow = context
            shadow.addFilter(.shadow(color: line.opacity(0.28), radius: radius * 0.05, x: 0, y: radius * 0.045))
            shadow.fill(left, with: .color(golden))
        }
        context.fill(left, with: .color(crumb))
        context.fill(coat, with: .color(raw))
        var crust = context
        crust.opacity = look.baked
        crust.fill(coat, with: .color(golden))
        if detail {
            crust.clip(to: coat)
            crust.stroke(arc(center, radius * 0.95, from: 205, to: 262), with: .color(.white.opacity(0.35)), style: StrokeStyle(lineWidth: radius * 0.03, lineCap: .round))
            crust.stroke(arc(center, radius * 0.97, from: 20, to: 170), with: .color(goldenShade), style: StrokeStyle(lineWidth: radius * 0.07, lineCap: .round))
        }
        if look.icing > 0.001 {
            let frosting = icing(look.icing, center, radius).intersection(coat)
            context.fill(frosting, with: .color(pink))
            if detail {
                var inside = context
                inside.clip(to: frosting)
                inside.stroke(arc(center, radius * 0.875, from: 10, to: 175), with: .color(pinkShade), style: StrokeStyle(lineWidth: radius * 0.06, lineCap: .round))
                inside.stroke(arc(center, radius * 0.79, from: 196, to: 238), with: .color(.white.opacity(0.6)), style: StrokeStyle(lineWidth: radius * 0.045, lineCap: .round))
                inside.stroke(arc(center, radius * 0.79, from: 246, to: 250), with: .color(.white.opacity(0.6)), style: StrokeStyle(lineWidth: radius * 0.045, lineCap: .round))
                scatter(look, in: inside, center, radius)
            }
            context.stroke(frosting, with: .color(line), style: StrokeStyle(lineWidth: width * 0.72, lineJoin: .round))
        }
        context.stroke(left, with: .color(line), style: StrokeStyle(lineWidth: width, lineJoin: .round))
    }

    /// The point of the ring where the last bite was, for Berry to stand at. Degrees, 0 at the top, clockwise.
    static func edge(_ share: Double) -> Angle { .degrees(share * 360 - 90) }

    // MARK: Shapes

    private static func square(_ center: CGPoint, _ radius: Double) -> CGRect {
        CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }

    private static func arc(_ center: CGPoint, _ radius: Double, from: Double, to: Double) -> Path {
        Path { $0.addArc(center: center, radius: radius, startAngle: .degrees(from), endAngle: .degrees(to), clockwise: false) }
    }

    private static func point(_ center: CGPoint, _ radius: Double, _ degrees: Double) -> CGPoint {
        CGPoint(x: center.x + radius * cos(degrees * .pi / 180), y: center.y + radius * sin(degrees * .pi / 180))
    }

    /// The eaten wedge with tooth marks on both of its edges. `depth` 1 is the bite itself.
    private static func gone(_ eaten: Double, _ center: CGPoint, _ radius: Double, depth: Double) -> Path {
        let end = -90 + eaten * 360
        var path = Path()
        path.move(to: center)
        path.addArc(center: center, radius: radius * 1.2, startAngle: .degrees(-90), endAngle: .degrees(end), clockwise: false)
        path.closeSubpath()
        let band = radius * (1 - hole)
        for (edge, turn) in [(end, 1.0), (-90.0, -1.0)] {
            for tooth in 0..<3 {
                let at = radius * hole + band * (Double(tooth) + 0.5) / 3
                let size = band * [0.2, 0.235, 0.205][tooth] * depth
                // Each tooth goes in a little further than the cut, by the same length at every radius.
                let shift = turn * band * 0.035 / at * 180 / .pi
                path = path.union(Path(ellipseIn: square(point(center, at, edge + shift), size)))
            }
        }
        return path
    }

    /// The coat of icing: a ring with a wavy edge, up to `share` of the way around, with a round front.
    private static func icing(_ share: Double, _ center: CGPoint, _ radius: Double) -> Path {
        func wave(_ base: Double, _ size: Double, _ shift: Double) -> Path {
            var path = Path()
            for step in 0..<120 {
                let turn = Double(step) / 120 * 2 * .pi
                let swell = sin(turn * 9 + shift) * size + sin(turn * 5 + shift * 2.3) * size * 0.55
                let at = CGPoint(x: center.x + radius * (base + swell) * cos(turn), y: center.y + radius * (base + swell) * sin(turn))
                if step == 0 { path.move(to: at) } else { path.addLine(to: at) }
            }
            path.closeSubpath()
            return path
        }
        let coat = wave(0.885, 0.016, 0.4).subtracting(wave(0.585, 0.013, 1.9))
        guard share < 0.999 else { return coat }
        var run = Path()
        let end = -90 + share * 360
        run.move(to: center)
        run.addArc(center: center, radius: radius * 1.2, startAngle: .degrees(-90), endAngle: .degrees(end), clockwise: false)
        run.closeSubpath()
        let middle = (0.885 + 0.585) / 2
        run = run.union(Path(ellipseIn: square(point(center, radius * middle, end), radius * 0.19)))
            .union(Path(ellipseIn: square(point(center, radius * middle, -90), radius * 0.19)))
        return coat.intersection(run)
    }

    private static func scatter(_ look: DonutLook, in context: GraphicsContext, _ center: CGPoint, _ radius: Double) {
        let count = 46
        let shown = Int((Double(count) * look.sprinkles).rounded())
        for index in 0..<shown {
            // A fixed golden-angle scatter: even, never in rows, the same every time.
            let turn = Double(index) * 137.508 + 20
            let lane = [0.66, 0.75, 0.83, 0.705, 0.79][index % 5]
            let pick = (Double(index) * 0.414_214 + 0.13).truncatingRemainder(dividingBy: 1)
            let color = pick < look.mix.carbs ? carbs : pick < look.mix.carbs + look.mix.protein ? protein : fat
            var one = context
            let at = point(center, radius * lane, turn)
            one.translateBy(x: at.x, y: at.y)
            one.rotate(by: .degrees(Double(index) * 77))
            let shape = Path(roundedRect: CGRect(x: -radius * 0.046, y: -radius * 0.019, width: radius * 0.092, height: radius * 0.038), cornerRadius: radius * 0.019)
            one.fill(shape, with: .color(color))
        }
    }
}
