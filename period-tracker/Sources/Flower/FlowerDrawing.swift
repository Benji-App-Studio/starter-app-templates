import SwiftUI

/// A flower with one petal for each day, drawn round its heart from the top, clockwise. Every number in it can be animated.
struct FlowerDrawing: View, Animatable {
    var petals: [Petal]
    var palette: PetalPalette
    /// How many petals are open. 12.5 means that the thirteenth is half open.
    var open: Double
    /// The petal that is held up, and how far (0 to 1).
    var chosen = 0.0
    var lift = 0.0
    /// 0 is the whole flower, 1 when every petal has let go and is out of sight.
    var fall = 0.0
    /// The size of the heart. The bud of a new flower starts small.
    var heart = 1.0
    /// Every petal this far open at once, for the breathing. Nil follows `open`.
    var breath: Double?
    var isPressed = false
    /// Where it stands when its picture is larger than the flower, so that falling petals have room. Nil fills the picture.
    var place: Place?

    struct Place { let center: CGPoint, radius: CGFloat }

    nonisolated var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, AnimatablePair<Double, Double>>> {
        get { .init(.init(open, chosen), .init(lift, .init(fall, heart))) }
        set {
            open = newValue.first.first; chosen = newValue.first.second
            lift = newValue.second.first; fall = newValue.second.second.first; heart = newValue.second.second.second
        }
    }

    var body: some View {
        Canvas { context, size in
            let center = place?.center ?? CGPoint(x: size.width / 2, y: size.height / 2), radius = place?.radius ?? min(size.width, size.height) / 2
            // Folded ones at the back. Of each kind every second petal lies behind, so each one shows its own tip.
            for isOpen in [false, true] {
                for layer in [1, 0] {
                    for index in petals.indices where index % 2 == layer && petals[index].kind != .bloom && ((breath ?? open) > Double(index)) == isOpen {
                        draw(index, layer: layer, in: context, center: center, radius: radius)
                    }
                }
            }
            // The likely day of ovulation is always in front, and so is the petal that is held up.
            for index in petals.indices where petals[index].kind == .bloom { draw(index, layer: 0, in: context, center: center, radius: radius) }
            let held = Int(chosen.rounded()) % max(1, petals.count)
            if lift > 0.01, petals.indices.contains(held) { draw(held, layer: held % 2, in: context, center: center, radius: radius) }
            drawHeart(in: context, center: center, radius: radius)
        }
        .accessibilityHidden(true)
    }

    // MARK: Petals

    private func draw(_ index: Int, layer: Int, in base: GraphicsContext, center: CGPoint, radius: CGFloat) {
        let count = petals.count, petal = petals[index], mark = Self.noise(index)
        let e = breath ?? Self.ease(min(1, max(0, open - Double(index))))
        let near = lift * max(0, 1 - Self.gap(Double(index), chosen, count) / 1.15)
        let gone = Self.part(fall, index: index, count: count)
        guard gone < 1 else { return }

        // Short and round for the period, long and slim for the rest.
        let isRose = petal.kind == .rose, full = (isRose ? 0.86 : 0.95) * (layer == 1 ? 1.0 : 0.93) + 0.025 * (mark - 0.5)
        let folded = 0.60 * (layer == 1 ? 1.0 : 0.90)
        let length = radius * (folded + (full - folded) * e) * (1 + 0.13 * near)
        let share = 2 * .pi * radius * 0.60 / CGFloat(count)
        let width = min(radius * 0.52, max(radius * 0.11, share * (isRose ? 2.35 : 2.05))) * (0.66 + 0.34 * e) * (1 + 0.16 * near)

        var context = base
        let angle = Double(index) / Double(count) * 2 * .pi + (mark - 0.5) * 0.35 / Double(count)
        if gone > 0 {
            // It lets go of the heart, turns over in the air and drops.
            let side = mark > 0.5 ? 1.0 : -1.0, t = gone
            context.translateBy(x: center.x + sin(angle) * radius * 0.5 + side * sin(t * 5 + mark * 6) * radius * 0.16 * t,
                                y: center.y - cos(angle) * radius * 0.5 + radius * 3.4 * t * t)
            context.rotate(by: .radians(angle + side * t * (1.6 + mark * 1.4)))
            let small = 1 - 0.34 * min(1, t * 2.4)
            context.scaleBy(x: small * (1 - 0.5 * abs(sin(t * 6 + mark * 3))), y: small)
            context.translateBy(x: 0, y: radius * 0.5)
            context.opacity = 1 - min(1, max(0, (t - 0.60) / 0.22))
        } else {
            context.translateBy(x: center.x, y: center.y)
            context.rotate(by: .radians(angle))
        }

        let shape = Self.petal(length: length, width: width, isRound: isRose, skew: (mark - 0.5) * 0.10)
        let tone = palette.pair(petal.kind), closed = palette.closed
        // What lies under it gets its shadow.
        var under = context
        under.opacity *= isPressed ? 0.10 : 0.20 + 0.16 * near
        under.translateBy(x: 0, y: isPressed ? 0.8 : 1.6 + 2.5 * near)
        under.scaleBy(x: 1.05, y: 1.01)
        under.fill(shape, with: .color(palette.shade))

        let ground = GraphicsContext.Shading.linearGradient(Gradient(stops: [.init(color: tone.heart, location: 0.12), .init(color: tone.tip, location: isRose ? 0.95 : 0.74)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: -length))
        if e < 1 {
            // Still folded: green, with a breath of the colour that will come.
            context.fill(shape, with: .linearGradient(Gradient(colors: [closed.heart, closed.tip]), startPoint: .zero, endPoint: CGPoint(x: 0, y: -length)))
            var hint = context
            hint.opacity *= petal.kind == .plain ? 0.34 : 0.62
            hint.fill(shape, with: .linearGradient(Gradient(stops: [.init(color: tone.tip.opacity(0), location: 0.45), .init(color: tone.tip, location: 1)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: -length)))
            var over = context
            over.opacity *= e
            over.fill(shape, with: ground)
        } else {
            context.fill(shape, with: ground)
        }
        if isPressed { context.fill(shape, with: .color(palette.shade.opacity(0.10 * mark))) }

        // A fold down the middle and light along the edge.
        var fold = Path()
        fold.move(to: CGPoint(x: 0, y: -length * 0.22))
        fold.addQuadCurve(to: CGPoint(x: width * (mark - 0.5) * 0.16, y: -length * 0.80), control: CGPoint(x: width * 0.05, y: -length * 0.5))
        context.stroke(fold, with: .color(tone.heart.opacity((isPressed ? 0.55 : 0.38) * (0.3 + 0.7 * e))), style: StrokeStyle(lineWidth: max(0.6, radius * 0.007), lineCap: .round))
        context.stroke(shape, with: .color((e < 1 ? closed.edge : tone.edge).opacity(isPressed ? 0.45 : 0.55)), lineWidth: max(0.5, radius * 0.0055))
        if near > 0.5 { context.stroke(shape, with: .color(.white.opacity((near - 0.5) * 2)), lineWidth: radius * 0.018) }

        // The fertile days carry a grain of pollen: they can be told apart without their colour.
        if petal.kind == .gold || petal.kind == .bloom, e > 0.5 {
            let size = radius * (petal.kind == .bloom ? 0.046 : 0.026)
            let box = CGRect(x: -size / 2, y: -length * 0.86 - size / 2, width: size, height: size)
            context.fill(Path(ellipseIn: box), with: .color(palette.pollen))
        }
        if petal.hasDew, e > 0.5 { drawDew(in: context, at: CGPoint(x: width * 0.06, y: -length * 0.66), size: min(width * 0.34, radius * 0.075)) }
    }

    private func drawDew(in context: GraphicsContext, at point: CGPoint, size: CGFloat) {
        let drop = CGRect(x: point.x - size / 2, y: point.y - size * 0.55, width: size, height: size * 1.1)
        if isPressed {
            context.stroke(Path(ellipseIn: drop), with: .color(palette.shade.opacity(0.5)), lineWidth: 0.7)
            return
        }
        context.fill(Path(ellipseIn: drop.offsetBy(dx: 0, dy: size * 0.16)), with: .color(palette.shade.opacity(0.28)))
        context.fill(Path(ellipseIn: drop), with: .linearGradient(Gradient(colors: [.white.opacity(0.35), .white.opacity(0.85)]), startPoint: CGPoint(x: drop.midX, y: drop.minY), endPoint: CGPoint(x: drop.midX, y: drop.maxY)))
        context.fill(Path(ellipseIn: CGRect(x: drop.minX + size * 0.2, y: drop.minY + size * 0.18, width: size * 0.26, height: size * 0.26)), with: .color(.white))
    }

    /// Base at zero, tip at (0, -length).
    nonisolated static func petal(length: CGFloat, width: CGFloat, isRound: Bool, skew: CGFloat) -> Path {
        let w = width / 2, belly: CGFloat = isRound ? 0.66 : 0.70, tip = CGPoint(x: skew * width, y: -length)
        var path = Path()
        path.move(to: .zero)
        path.addCurve(to: CGPoint(x: w, y: -length * belly), control1: CGPoint(x: w * 0.26, y: -length * 0.14), control2: CGPoint(x: w, y: -length * 0.38))
        path.addCurve(to: tip, control1: CGPoint(x: w, y: -length * (isRound ? 0.92 : 0.90)), control2: CGPoint(x: w * (isRound ? 0.52 : 0.30), y: -length * (isRound ? 1.0 : 0.985)))
        path.addCurve(to: CGPoint(x: -w, y: -length * belly), control1: CGPoint(x: -w * (isRound ? 0.52 : 0.30), y: -length * (isRound ? 1.0 : 0.985)), control2: CGPoint(x: -w, y: -length * (isRound ? 0.92 : 0.90)))
        path.addCurve(to: .zero, control1: CGPoint(x: -w, y: -length * 0.38), control2: CGPoint(x: -w * 0.26, y: -length * 0.14))
        path.closeSubpath()
        return path
    }

    // MARK: Heart

    private func drawHeart(in context: GraphicsContext, center: CGPoint, radius: CGFloat) {
        let r = radius * 0.20 * heart
        guard r > 0.5 else { return }
        let box = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
        context.fill(Path(ellipseIn: box.insetBy(dx: -r * 0.10, dy: -r * 0.10).offsetBy(dx: 0, dy: r * 0.08)), with: .color(palette.shade.opacity(isPressed ? 0.12 : 0.28)))
        context.fill(Path(ellipseIn: box), with: .radialGradient(Gradient(colors: [palette.heart, palette.heartEdge]), center: CGPoint(x: center.x - r * 0.2, y: center.y - r * 0.3), startRadius: 0, endRadius: r * 1.2))
        // Seeds, set the way a real flower sets them.
        let seeds = 46
        for index in 0..<seeds {
            let t = (Double(index) + 0.5) / Double(seeds), angle = Double(index) * 2.399963, far = r * 0.90 * sqrt(t), size = r * (0.07 + 0.09 * t)
            let spot = CGRect(x: center.x + cos(angle) * far - size / 2, y: center.y + sin(angle) * far - size / 2, width: size, height: size)
            context.fill(Path(ellipseIn: spot), with: .color(palette.seed.opacity(0.45 + 0.55 * t)))
        }
    }

    // MARK: Numbers

    /// 0 to 1, always the same for the same petal.
    nonisolated static func noise(_ index: Int) -> Double {
        let value = sin(Double(index) * 12.9898 + 4.1) * 43_758.5453
        return value - value.rounded(.down)
    }

    private static func ease(_ t: Double) -> Double { t * t * (3 - 2 * t) }

    /// The way round from one petal to another, whichever side is shorter.
    private static func gap(_ a: Double, _ b: Double, _ count: Int) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: Double(count))
        return min(d, Double(count) - d)
    }

    /// Petals let go one after another, not in order.
    private static func part(_ fall: Double, index: Int, count: Int) -> Double {
        let start = (Double(index) / Double(count) * 0.7 + noise(index + 7) * 0.3) * 0.55
        return min(1, max(0, (fall - start) / 0.45))
    }
}
