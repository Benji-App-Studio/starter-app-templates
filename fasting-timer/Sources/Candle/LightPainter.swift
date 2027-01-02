import SwiftUI

/// The light: the dark of the evening that lies over the room, the flame, its glow, the match and the smoke, and the
/// hours beside the candle, which must be read in both.
struct LightPainter {
    let frame: CandleFrame
    let layout: TableLayout
    private let place: CandlePlace

    init(frame: CandleFrame, layout: TableLayout) {
        self.frame = frame
        self.layout = layout
        place = CandlePlace(frame, layout)
    }

    /// The flame never stands quite still.
    private var flicker: Double { 1 + 0.018 * sin(frame.time * 7.3) + 0.012 * sin(frame.time * 12.7 + 1) }
    private var flameSize: CGFloat { 1 - 0.34 * frame.panel }

    // MARK: Dark (multiplied with the room)

    func paintDark(_ context: inout GraphicsContext, size: CGSize) {
        let area = Path(CGRect(origin: .zero, size: size))
        context.fill(area, with: .color(.white))
        context.blendMode = .multiply
        let dark = frame.candlelight
        if dark > 0.001 {
            // It comes in from the edges: first only the corners get dark.
            let reach = 1500 - 860 * dark
            let lit = frame.flame
            func shade(_ near: (Double, Double, Double), _ far: (Double, Double, Double), _ amount: Double) -> Color {
                let c = (near.0 * lit + far.0 * (1 - lit), near.1 * lit + far.1 * (1 - lit), near.2 * lit + far.2 * (1 - lit))
                return Color(red: 1 - (1 - c.0) * amount, green: 1 - (1 - c.1) * amount, blue: 1 - (1 - c.2) * amount)
            }
            let edge = min(1, dark * 1.5)
            context.fill(area, with: .radialGradient(
                Gradient(stops: [
                    .init(color: shade((1, 0.92, 0.76), (0.40, 0.36, 0.50), dark), location: 0),
                    .init(color: shade((0.96, 0.72, 0.50), (0.34, 0.30, 0.45), dark), location: 0.14),
                    .init(color: shade((0.66, 0.43, 0.38), (0.27, 0.23, 0.38), dark), location: 0.34),
                    .init(color: shade((0.36, 0.23, 0.30), (0.20, 0.16, 0.29), edge), location: 0.58),
                    .init(color: shade((0.14, 0.10, 0.19), (0.13, 0.10, 0.20), edge), location: 1),
                ]),
                center: CGPoint(x: place.wick.x + 14, y: place.wick.y - 12), startRadius: 0, endRadius: reach * (dark > 0.9 ? flicker : 1)))
        }
        if frame.dusk > 0.001 {
            // The lamp over the table, for the dark look with nothing burning.
            func lamp(_ r: Double, _ g: Double, _ b: Double) -> Color {
                Color(red: 1 - (1 - r) * frame.dusk, green: 1 - (1 - g) * frame.dusk, blue: 1 - (1 - b) * frame.dusk)
            }
            context.fill(area, with: .radialGradient(
                Gradient(stops: [.init(color: lamp(0.86, 0.76, 0.72), location: 0), .init(color: lamp(0.50, 0.42, 0.52), location: 0.45),
                                 .init(color: lamp(0.18, 0.14, 0.26), location: 1)]),
                center: CGPoint(x: size.width * 0.62, y: layout.table(frame.panel) - 90), startRadius: 0, endRadius: size.width * 1.35))
        }
    }

    // MARK: Light

    func paintLight(_ context: inout GraphicsContext, size: CGSize) {
        if frame.pot < 0.5 { paintLabels(context) }
        if frame.flame > 0.004 {
            paintGlow(context)
            paintFlame(context, at: place.wick, size: frame.flame * flameSize, lean: lean)
        }
        if let age = frame.smokeAge { paintSmoke(context, age: age) }
        if frame.match > 0.004, !frame.isLit || frame.flame < 0.9 { paintMatch(context) }
    }

    /// To the left is negative. Its own play, the breath that blows it out, and the finger it bends away from.
    private var lean: CGFloat {
        let t = frame.time
        var value = 2.2 * sin(t * 2.1) + 1.4 * sin(t * 3.7 + 0.8) + 0.9 * sin(t * 6.1)
        value -= frame.gust * 46
        if let finger = frame.finger {
            let dx = place.wick.x - finger.x, dy = (place.wick.y - 26) - finger.y
            let distance = max(20, hypot(dx, dy))
            if distance < 120 { value += (dx >= 0 ? 1 : -1) * (1 - distance / 120) * 40 }
        }
        return value
    }

    private func paintGlow(_ context: GraphicsContext) {
        var glow = context
        glow.blendMode = .plusLighter
        let strength = frame.flame * (0.35 + 0.65 * frame.candlelight) * flicker
        let center = CGPoint(x: place.wick.x, y: place.wick.y - 22)
        glow.fill(Path(ellipseIn: CGRect(x: center.x - 190, y: center.y - 190, width: 380, height: 380)), with: .radialGradient(
            Gradient(stops: [.init(color: Color(hex: 0xFFB347).opacity(0.50 * strength), location: 0), .init(color: Color(hex: 0xFF8A2B).opacity(0.18 * strength), location: 0.32),
                             .init(color: Color(hex: 0xFF7A1F).opacity(0), location: 1)]), center: center, startRadius: 4, endRadius: 190))
        // The wax under the flame is lit from inside.
        let depth = min(96, place.base - place.top)
        guard depth > 8 else { return }
        let wax = CGRect(x: place.x - place.width / 2 + 1, y: place.top - 2, width: place.width - 2, height: depth)
        glow.fill(Path(roundedRect: wax, cornerRadius: 6), with: .linearGradient(
            Gradient(colors: [Color(hex: 0xFFC46A).opacity(0.62 * strength), Color(hex: 0xFF9A3A).opacity(0)]),
            startPoint: CGPoint(x: 0, y: wax.minY), endPoint: CGPoint(x: 0, y: wax.maxY)))
    }

    private func paintFlame(_ context: GraphicsContext, at wick: CGPoint, size: CGFloat, lean: CGFloat) {
        let breath = 1 + 0.05 * sin(frame.time * 5.2) + 0.03 * sin(frame.time * 9.1)
        let flat = min(1, abs(lean) / 46)
        let height = 56 * size * breath * (1 - 0.42 * flat), width = 21 * size
        var halo = context
        halo.addFilter(.blur(radius: 7 * size + 0.5))
        halo.fill(flame(wick, width * 1.5, height * 1.06, lean), with: .color(Color(hex: 0xFF9A2E).opacity(0.75)))
        context.fill(flame(wick, width, height, lean), with: .linearGradient(
            Gradient(stops: [.init(color: Color(hex: 0xFF8A1E), location: 0), .init(color: Color(hex: 0xFFC13D), location: 0.42), .init(color: Color(hex: 0xFFE08A), location: 0.85),
                             .init(color: Color(hex: 0x6C9BEA).opacity(0.85), location: 1)]),
            startPoint: CGPoint(x: wick.x, y: wick.y - height), endPoint: CGPoint(x: wick.x, y: wick.y + 5)))
        var core = context
        core.addFilter(.blur(radius: 1.6))
        core.fill(flame(CGPoint(x: wick.x, y: wick.y - 4 * size), width * 0.56, height * 0.62, lean * 0.6), with: .color(Color(hex: 0xFFFBEA)))
    }

    /// A drop that stands on its round end, with its tip `lean` to the side.
    private func flame(_ foot: CGPoint, _ width: CGFloat, _ height: CGFloat, _ lean: CGFloat) -> Path {
        let half = width / 2
        let tip = CGPoint(x: foot.x + lean, y: foot.y - height)
        var path = Path()
        path.move(to: CGPoint(x: foot.x, y: foot.y + half * 0.46))
        path.addCurve(to: tip, control1: CGPoint(x: foot.x - half * 1.75, y: foot.y + half * 0.2), control2: CGPoint(x: foot.x - half * 0.72 + lean * 0.35, y: foot.y - height * 0.56))
        path.addCurve(to: CGPoint(x: foot.x, y: foot.y + half * 0.46), control1: CGPoint(x: foot.x + half * 0.72 + lean * 0.35, y: foot.y - height * 0.56), control2: CGPoint(x: foot.x + half * 1.75, y: foot.y + half * 0.2))
        path.closeSubpath()
        return path
    }

    /// Three soft ribbons that wind around each other, get wide, and thin out from below.
    private func paintSmoke(_ context: GraphicsContext, age: Double) {
        let fade = min(1, age / 0.3) * max(0, 1 - max(0, age - 2.6) / 2.2)
        guard fade > 0 else { return }
        let foot = CGPoint(x: layout.candleX + 1, y: layout.base(frame.panel) - 7 - frame.smokeFrom * place.hour - 22)
        let reach = foot.y - layout.safeTop - 60
        for strand in 0..<3 {
            let phase = Double(strand) * 2.1
            let head = min(1.06, 1 - pow(1 - min(1, age / (2.1 + Double(strand) * 0.3)), 2)), tail = max(0, (age - 1.5) / 3.0)
            guard head - tail > 0.03 else { continue }
            let steps = 30
            var left: [CGPoint] = [], right: [CGPoint] = []
            for step in 0...steps {
                let part = Double(step) / Double(steps)
                let u = tail + (head - tail) * part
                let swing = 4 + 46 * u * u
                let x = foot.x + sin(u * 5.2 - age * 1.9 + phase) * swing + sin(u * 11 - age * 2.6 + phase * 2) * 7 * u
                let y = foot.y - u * reach
                let half = (1.2 + 13 * u * (0.65 + 0.35 * sin(u * 8 - age * 1.4 + phase))) * sin(.pi * min(1, 0.12 + part * 0.88)).magnitude.squareRoot()
                left.append(CGPoint(x: x - half, y: y))
                right.append(CGPoint(x: x + half, y: y))
            }
            var ribbon = Path()
            ribbon.addLines(left + right.reversed())
            ribbon.closeSubpath()
            var layer = context
            layer.addFilter(.blur(radius: 5 + CGFloat(strand)))
            layer.fill(ribbon, with: .linearGradient(
                Gradient(colors: [Color(hex: 0xF1EAF6).opacity(0.10 * fade), Color(hex: 0xF1EAF6).opacity(0.42 * fade), Color(hex: 0xF1EAF6).opacity(0.66 * fade)]),
                startPoint: CGPoint(x: 0, y: foot.y - head * reach), endPoint: CGPoint(x: 0, y: foot.y)))
        }
    }

    private func paintMatch(_ context: GraphicsContext) {
        let near = frame.match
        // From the lower right up to the wick.
        let away = CGPoint(x: layout.size.width * 0.62, y: layout.base(frame.panel) + 90)
        let tip = CGPoint(x: away.x + (place.wick.x + 5 - away.x) * near, y: away.y + (place.wick.y - 3 - away.y) * near - sin(near * .pi) * 46)
        var stick = context
        stick.opacity = min(1, near * 5)
        stick.translateBy(x: tip.x, y: tip.y)
        stick.rotate(by: .degrees(-38))
        stick.fill(Path(roundedRect: CGRect(x: -2.4, y: 0, width: 4.8, height: 92), cornerRadius: 2), with: .linearGradient(
            Gradient(colors: [Color(hex: 0xE9C79A), Color(hex: 0xB98A57)]), startPoint: .zero, endPoint: CGPoint(x: 4, y: 0)))
        stick.fill(Path(ellipseIn: CGRect(x: -4, y: -5, width: 8, height: 13)), with: .color(Color(hex: 0x5A2A22)))
        var flameContext = context
        flameContext.opacity = min(1, near * 5)
        paintFlame(flameContext, at: CGPoint(x: tip.x, y: tip.y - 2), size: 0.62, lean: (1 - near) * 8 + lean * 0.4)
    }

    // MARK: The hours beside the candle

    private func paintLabels(_ context: GraphicsContext) {
        let whole = Int(frame.hours.rounded())
        guard whole > 0, frame.aside > -0.6 else { return }
        var context = context
        context.opacity = 1 + min(0, frame.aside * 2)
        let right = place.x - layout.candleWidth / 2 - 13
        // As many names as there is room for.
        let step = [1, 2, 3, 4, 6, 8].first { CGFloat($0) * place.hour >= 32 } ?? 8
        let ink = blend(from: 0x1A2340, to: 0xFFF0D8)
        for hour in 0...whole {
            let order = frame.hours - Double(hour)
            let strength = min(1, max(0, frame.pressed - order))
            guard strength > 0 else { continue }
            let y = place.base - CGFloat(hour) * place.hour
            let isBurned = Double(hour) > frame.left + 0.1 && frame.isLit
            // Burned down: only when it was lit and when it was out.
            let isDone = frame.isLit && frame.left <= 0
            let isNamed = hour == 0 || hour == whole || (!isDone && hour % step == 0 && whole - hour >= step)
            // The last one stands beside the dish.
            let right = hour == 0 ? place.x - layout.candleWidth * 1.12 * (1 - 0.22 * frame.panel) - 14 : right
            let mark = CGRect(x: right + 2, y: y - 0.75, width: isNamed ? 8 : 4.5, height: 1.5)
            context.fill(Path(mark), with: .color(ink.opacity((isBurned ? 0.28 : 0.75) * strength)))
            guard isNamed else { continue }
            let time = frame.end.addingTimeInterval(Double(-hour) * 3600)
            let isEdge = hour == 0 || hour == whole
            let text = context.resolve(Text(CandleTime.short(time))
                .font(.custom("Sora-SemiBold", fixedSize: isEdge ? 13 : 11.5))
                .foregroundStyle(ink.opacity((isBurned && !isEdge ? 0.42 : isEdge ? 1 : 0.82) * strength)))
            context.draw(text, at: CGPoint(x: right - 3 - (1 - strength) * 8, y: y), anchor: .trailing)
        }
    }

    /// Dark words on the light wall, light words in the dark.
    private func blend(from day: UInt32, to night: UInt32) -> Color {
        let dark = max(frame.candlelight, frame.dusk)
        return Color(hex: HexColor.mix(day, towards: night, by: dark > 0.45 ? 1 : dark < 0.3 ? 0 : (dark - 0.3) / 0.15))
    }
}
