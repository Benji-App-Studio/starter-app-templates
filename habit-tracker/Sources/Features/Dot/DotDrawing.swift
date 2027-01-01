import SwiftUI

/// Draws Dot, a round drop of ink with a leaf, in a square of 100 by 100 units. Everything is a shape,
/// so every part can move.
struct DotDrawing {
    var mood = DotMood.smile
    /// Seconds, for blinking and waving. Zero stands still.
    var time: TimeInterval = 0

    private let coat = Theme.accent
    private let line = Theme.line
    private let leaf = HabitColor.mint.ink
    private let belly = HabitColor.butter.ink
    private let cheek = HabitColor.rose.ink
    /// The eyes and the mouth stay dark on the red coat, in the dark too.
    private let face = Color(light: 0x20223F, dark: 0x20223F)

    /// Dot standing, with feet and arms.
    func standing(in context: inout GraphicsContext, size: CGSize) {
        let unit = size.width / 100
        context.scaleBy(x: unit, y: unit)
        let center = CGPoint(x: 50, y: 56)
        for side in [-1.0, 1.0] {
            outlined(Path(ellipseIn: CGRect(x: 50 + side * 14 - 8, y: 86, width: 16, height: 9)), in: &context)
            arm(side: side, in: &context)
        }
        leaves(at: CGPoint(x: 50, y: 21), in: &context)
        ball(center: center, radius: 35, in: &context)
    }

    /// Dot rolled up: only the drop, its leaf and its face.
    func rolled(in context: inout GraphicsContext, size: CGSize) {
        let unit = size.width / 100
        context.scaleBy(x: unit, y: unit)
        leaves(at: CGPoint(x: 50, y: 9), in: &context)
        ball(center: CGPoint(x: 50, y: 51), radius: 43, in: &context)
    }

    private func ball(center: CGPoint, radius: CGFloat, in context: inout GraphicsContext) {
        let round = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        context.fill(round, with: .color(coat))
        let patch = Path(ellipseIn: CGRect(x: center.x - radius * 0.5, y: center.y + radius * 0.34, width: radius, height: radius * 0.95))
        context.fill(patch.intersection(round), with: .color(belly))
        context.fill(shade(center: center, radius: radius), with: .color(face.opacity(0.26)))
        // The outline is a hair off, the small slip every hand print has.
        context.stroke(round.offsetBy(dx: 0.9, dy: 0.7), with: .color(line), lineWidth: 2.6)
        features(center: center, radius: radius, in: &context)
    }

    /// Shade made of dots, larger toward the lower right, like everything else here.
    private func shade(center: CGPoint, radius: CGFloat) -> Path {
        let step = radius / 7
        return Path { path in
            for column in -7...7 {
                for row in -7...7 {
                    let x = CGFloat(column) + (row.isMultiple(of: 2) ? 0.5 : 0)
                    let away = (x + CGFloat(row)) / 14 - 0.18
                    let dot = step * min(0.52, away * 0.95)
                    guard away > 0, hypot(x, CGFloat(row)) * step + dot < radius else { continue }
                    path.addEllipse(in: CGRect(x: center.x + x * step - dot, y: center.y + CGFloat(row) * step - dot, width: dot * 2, height: dot * 2))
                }
            }
        }
    }

    private func features(center: CGPoint, radius: CGFloat, in context: inout GraphicsContext) {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: center.x + x * radius, y: center.y + y * radius) }
        let stroke = StrokeStyle(lineWidth: radius * 0.075, lineCap: .round, lineJoin: .round)
        for side in [-1.0, 1.0] {
            let spot = point(side * 0.56, 0.1)
            context.fill(Path(ellipseIn: CGRect(x: spot.x - radius * 0.13, y: spot.y - radius * 0.08, width: radius * 0.26, height: radius * 0.16)), with: .color(cheek))
            eye(at: point(side * 0.34 + (mood == .curious ? 0.05 : 0), mood == .curious ? -0.2 : -0.12), radius: radius, stroke: stroke, in: &context)
        }
        var mouth = Path()
        switch mood {
        case .smile, .curious:
            mouth.move(to: point(-0.13, 0.1))
            mouth.addQuadCurve(to: point(0.13, 0.1), control: point(0, 0.27))
            context.stroke(mouth, with: .color(face), style: stroke)
        case .cheer:
            mouth.move(to: point(-0.2, 0.04))
            mouth.addQuadCurve(to: point(0.2, 0.04), control: point(0, 0.09))
            mouth.addQuadCurve(to: point(-0.2, 0.04), control: point(0, 0.52))
            context.fill(mouth, with: .color(face))
        case .sleepy:
            context.fill(Path(ellipseIn: CGRect(x: center.x - radius * 0.07, y: center.y + radius * 0.07, width: radius * 0.14, height: radius * 0.12)), with: .color(face))
        case .sad:
            mouth.move(to: point(-0.13, 0.22))
            mouth.addQuadCurve(to: point(0.13, 0.22), control: point(0, 0.06))
            context.stroke(mouth, with: .color(face), style: stroke)
        }
    }

    private func eye(at spot: CGPoint, radius: CGFloat, stroke: StrokeStyle, in context: inout GraphicsContext) {
        let wide = radius * 0.1
        // A blink of a seventh of a second, every four.
        let blinks = time > 0 && time.truncatingRemainder(dividingBy: 4.1) < 0.14
        if mood == .cheer || mood == .sleepy || blinks {
            let bend: CGFloat = mood == .cheer ? -radius * 0.17 : radius * 0.12
            var lid = Path()
            lid.move(to: CGPoint(x: spot.x - wide, y: spot.y))
            lid.addQuadCurve(to: CGPoint(x: spot.x + wide, y: spot.y), control: CGPoint(x: spot.x, y: spot.y + bend))
            context.stroke(lid, with: .color(face), style: stroke)
        } else {
            context.fill(Path(ellipseIn: CGRect(x: spot.x - wide * 0.82, y: spot.y - wide * 1.15, width: wide * 1.64, height: wide * 2.3)), with: .color(face))
            let glint = wide * 0.42
            context.fill(Path(ellipseIn: CGRect(x: spot.x - wide * 0.1, y: spot.y - wide * 0.85, width: glint, height: glint)), with: .color(.white))
        }
    }

    private func leaves(at stem: CGPoint, in context: inout GraphicsContext) {
        let sway = time > 0 ? sin(time * 1.7) * 5 : 0
        for (angle, length) in [(-52.0, 17.0), (34.0, 20.0)] {
            var blade = Path()
            blade.move(to: .zero)
            blade.addQuadCurve(to: CGPoint(x: 0, y: -length), control: CGPoint(x: -length * 0.55, y: -length * 0.55))
            blade.addQuadCurve(to: .zero, control: CGPoint(x: length * 0.55, y: -length * 0.55))
            let turned = blade.applying(CGAffineTransform(translationX: stem.x, y: stem.y).rotated(by: (angle + sway) * .pi / 180))
            context.fill(turned, with: .color(leaf))
            context.stroke(turned, with: .color(line), lineWidth: 2)
        }
    }

    private func arm(side: Double, in context: inout GraphicsContext) {
        let rest: Double = mood == .cheer ? 142 : 28
        let wave = mood == .cheer && time > 0 ? sin(time * 11) * 12 : 0
        let shape = Path(roundedRect: CGRect(x: -5, y: 0, width: 10, height: 20), cornerRadius: 5)
        let place = CGAffineTransform(translationX: 50 + side * 32, y: 56).rotated(by: -side * (rest + wave) * .pi / 180)
        outlined(shape.applying(place), in: &context)
    }

    private func outlined(_ path: Path, in context: inout GraphicsContext) {
        context.fill(path, with: .color(coat))
        context.stroke(path, with: .color(line), lineWidth: 2.4)
    }
}
