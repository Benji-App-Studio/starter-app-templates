import SwiftUI

/// A drawn glass whose water really moves: it rises with each glass and keeps a small wave.
struct WaterGlass: View, @MainActor Animatable {
    /// 0 empty, 1 full.
    var level: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase

    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion || phase != .active || level <= 0)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000)
            Canvas { context, size in draw(in: context, size: size, t: t) }
        }
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize, t: Double) {
        let stroke = max(2.5, size.width * 0.045)
        let box = CGRect(origin: .zero, size: size).insetBy(dx: stroke, dy: stroke)
        let slant = box.width * 0.13
        let corner = box.width * 0.14
        var glass = Path()
        glass.move(to: CGPoint(x: box.minX, y: box.minY))
        glass.addLine(to: CGPoint(x: box.minX + slant, y: box.maxY - corner))
        glass.addQuadCurve(to: CGPoint(x: box.minX + slant + corner, y: box.maxY), control: CGPoint(x: box.minX + slant, y: box.maxY))
        glass.addLine(to: CGPoint(x: box.maxX - slant - corner, y: box.maxY))
        glass.addQuadCurve(to: CGPoint(x: box.maxX - slant, y: box.maxY - corner), control: CGPoint(x: box.maxX - slant, y: box.maxY))
        glass.addLine(to: CGPoint(x: box.maxX, y: box.minY))
        glass.closeSubpath()
        context.fill(glass, with: .color(Theme.water.opacity(0.14)))
        if level > 0.01 {
            var water = context
            water.clip(to: glass)
            let top = box.maxY - box.height * 0.9 * min(level, 1)
            for layer in 0..<2 {
                var wave = Path()
                wave.move(to: CGPoint(x: box.minX, y: box.maxY))
                for step in 0...24 {
                    let x = box.minX + box.width * Double(step) / 24
                    let y = top + sin(Double(step) / 24 * .pi * 2 + t * (layer == 0 ? 1.7 : -2.1) + Double(layer) * 2) * box.height * 0.022
                    wave.addLine(to: CGPoint(x: x, y: y + Double(layer) * box.height * 0.03))
                }
                wave.addLine(to: CGPoint(x: box.maxX, y: box.maxY))
                wave.closeSubpath()
                water.fill(wave, with: .color(Theme.water.opacity(layer == 0 ? 0.5 : 0.95)))
            }
        }
        context.stroke(glass, with: .color(Theme.glassLine), style: StrokeStyle(lineWidth: stroke, lineJoin: .round))
        var shine = Path()
        shine.move(to: CGPoint(x: box.minX + box.width * 0.2, y: box.minY + box.height * 0.16))
        shine.addLine(to: CGPoint(x: box.minX + box.width * 0.24, y: box.minY + box.height * 0.5))
        context.stroke(shine, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: stroke, lineCap: .round))
    }
}
