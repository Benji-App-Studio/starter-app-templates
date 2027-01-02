import SwiftUI

/// Pot, earth, stem and leaves. `growth` runs from a seed in the earth (0) to the full height (1).
struct PlantDrawing: View, Animatable {
    enum Part { case pot, plant }

    let part: Part
    let layout: SillLayout
    var growth: Double
    var isDark: Bool

    nonisolated var animatableData: Double {
        get { growth }
        set { growth = newValue }
    }

    var body: some View {
        Canvas { context, _ in
            guard part == .pot else { return plant(in: context) }
            let pot = potShape
            shadow(in: context)
            context.fill(pot, with: .linearGradient(Gradient(colors: isDark ? [hex(0x2C6B69), hex(0x17403F)] : [hex(0x58A9A1), hex(0x2B7671)]), startPoint: CGPoint(x: soil.x - size.width / 2, y: soil.y), endPoint: CGPoint(x: soil.x + size.width / 2, y: soil.y + size.height)))
            // The glaze shines on one side.
            let shine = CGRect(x: soil.x - size.width * 0.33, y: soil.y + size.height * 0.24, width: size.width * 0.09, height: size.height * 0.46)
            context.fill(Path(ellipseIn: shine), with: .color(.white.opacity(isDark ? 0.16 : 0.34)))
            let rim = CGRect(x: soil.x - size.width * 0.54, y: soil.y - size.height * 0.07, width: size.width * 1.08, height: size.height * 0.20)
            context.fill(Path(roundedRect: rim, cornerRadius: rim.height * 0.45), with: .linearGradient(Gradient(colors: isDark ? [hex(0x3C8480), hex(0x225452)] : [hex(0x7CC4BB), hex(0x3C8A84)]), startPoint: CGPoint(x: rim.minX, y: rim.minY), endPoint: CGPoint(x: rim.maxX, y: rim.maxY)))
            let earth = CGRect(x: soil.x - size.width * 0.45, y: soil.y - size.height * 0.075, width: size.width * 0.90, height: size.height * 0.12)
            context.fill(Path(ellipseIn: earth), with: .color(hex(isDark ? 0x2A1813 : 0x5A382A)))
            if growth < 0.12 { seed(in: context, t: growth / 0.12) }
        }
        .frame(width: layout.size.width, height: layout.size.height)
        .accessibilityHidden(true)
    }

    private var size: CGSize { layout.pot }
    private var soil: CGPoint { layout.soil }
    private func hex(_ value: UInt32) -> Color { Color(red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255) }

    private var potShape: Path {
        let w = size.width / 2, h = size.height * 0.93
        var path = Path()
        path.move(to: CGPoint(x: soil.x - w, y: soil.y))
        path.addCurve(to: CGPoint(x: soil.x - w * 0.62, y: soil.y + h), control1: CGPoint(x: soil.x - w * 1.02, y: soil.y + h * 0.5), control2: CGPoint(x: soil.x - w * 0.86, y: soil.y + h * 0.98))
        path.addLine(to: CGPoint(x: soil.x + w * 0.62, y: soil.y + h))
        path.addCurve(to: CGPoint(x: soil.x + w, y: soil.y), control1: CGPoint(x: soil.x + w * 0.86, y: soil.y + h * 0.98), control2: CGPoint(x: soil.x + w * 1.02, y: soil.y + h * 0.5))
        path.closeSubpath()
        return path
    }

    private func shadow(in context: GraphicsContext) {
        var soft = context
        soft.addFilter(.blur(radius: 7))
        soft.fill(Path(ellipseIn: CGRect(x: soil.x - size.width * 0.50, y: layout.foot - 9, width: size.width * 1.30, height: 15)), with: .color(.black.opacity(isDark ? 0.5 : 0.20)))
    }

    private func seed(in context: GraphicsContext, t: Double) {
        let r = size.width * 0.085
        var one = context
        one.translateBy(x: soil.x, y: soil.y - r * 0.55 + r * t)
        one.rotate(by: .degrees(-24))
        one.opacity = 1 - t
        one.fill(Path(ellipseIn: CGRect(x: -r, y: -r * 0.68, width: r * 2, height: r * 1.36)), with: .linearGradient(Gradient(colors: [hex(0xF6CF7C), hex(0xB9772A)]), startPoint: CGPoint(x: -r, y: -r), endPoint: CGPoint(x: r, y: r)))
    }

    // MARK: Stem

    /// A point on the stem; 0 is in the earth, 1 at the heart of the flower.
    private func point(_ t: Double) -> CGPoint {
        let a = CGPoint(x: soil.x, y: soil.y), b = layout.center, side = min(16, (a.y - b.y) * 0.07)
        return CGPoint(x: a.x + sin(t * .pi * 1.15) * side, y: a.y + (b.y - a.y) * t)
    }

    private func plant(in context: GraphicsContext) {
        let tall = max(0, (growth - 0.06) / 0.94)
        guard tall > 0 else { return }
        var path = Path()
        path.move(to: point(0))
        for step in 1...24 { path.addLine(to: point(Double(step) / 24 * tall)) }
        let wide = 2.5 + layout.radius * 0.032 * min(1, tall * 1.3)
        context.stroke(path, with: .linearGradient(Gradient(colors: isDark ? [hex(0x3F7F5C), hex(0x6FB387)] : [hex(0x3E8660), hex(0x7DBB84)]), startPoint: point(0), endPoint: point(1)), style: StrokeStyle(lineWidth: wide, lineCap: .round, lineJoin: .round))
        // The first two come out of the seed, the others sit on the free part of the stem.
        let free = Double((soil.y - layout.center.y - layout.radius) / max(1, soil.y - layout.center.y))
        leaf(in: context, at: max(0.05, free * 0.30), tall: tall, from: 0.16, size: 0.42, left: true)
        leaf(in: context, at: max(0.08, free * 0.55), tall: tall, from: 0.30, size: 0.46, left: false)
        // While the plant is young there is no flower that hides the stem.
        leaf(in: context, at: 0.42, tall: tall, from: 0.52, size: 0.34, left: true)
        leaf(in: context, at: 0.60, tall: tall, from: 0.70, size: 0.28, left: false)
    }

    private func leaf(in context: GraphicsContext, at place: Double, tall: Double, from start: Double, size share: Double, left: Bool) {
        let t = min(1, max(0, (tall - start) / 0.26)), open = t * t * (3 - 2 * t)
        guard open > 0.01 else { return }
        let length = min(layout.radius, 130) * share * open, wide = length * 0.44
        var one = context
        let root = point(min(place, tall))
        one.translateBy(x: root.x, y: root.y)
        one.rotate(by: .degrees((left ? -1 : 1) * (30 + 32 * open)))
        let shape = FlowerDrawing.petal(length: length, width: wide, isRound: false, skew: left ? -0.2 : 0.2)
        one.fill(shape, with: .linearGradient(Gradient(colors: isDark ? [hex(0x2F6A4B), hex(0x5FA57B)] : [hex(0x3F8A62), hex(0x8CC88F)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: -length)))
        var vein = Path()
        vein.move(to: CGPoint(x: 0, y: -length * 0.08))
        vein.addQuadCurve(to: CGPoint(x: (left ? -0.10 : 0.10) * wide, y: -length * 0.86), control: CGPoint(x: wide * 0.05, y: -length * 0.5))
        one.stroke(vein, with: .color(.white.opacity(isDark ? 0.20 : 0.42)), lineWidth: 1)
    }
}
