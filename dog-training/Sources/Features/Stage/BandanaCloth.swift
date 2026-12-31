import SwiftUI

/// The mint cloth with its white dots, and Biscuit running in front with a corner of it round his neck.
/// `progress` 0 is left of the screen, 1 covers it, 2 is past the right edge.
struct BandanaCloth: View, Animatable {
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private static let dog: CGFloat = 230

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let neck = CGPoint(x: Self.front(progress, in: size), y: size.height * 0.62)
            ZStack(alignment: .topLeading) {
                Canvas { canvas, _ in draw(&canvas, in: size, neck: neck) }
                Mascot(pose: .trot, size: Self.dog, moves: true)
                    // His neck is right of and above the middle of the picture.
                    .position(x: neck.x - Self.dog * 0.06, y: neck.y + Self.dog * 0.1)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    /// How far back the cloth hangs at the top and bottom of the screen.
    private static func trail(_ size: CGSize) -> CGFloat { size.width * 0.75 }

    /// The corner at Biscuit's neck: he ends the first half outside, with the whole screen covered.
    private static func front(_ progress: Double, in size: CGSize) -> CGFloat {
        let from = -dog * 0.6, to = size.width + trail(size)
        return from + (to - from) * min(progress, 1)
    }

    private func draw(_ canvas: inout GraphicsContext, in size: CGSize, neck: CGPoint) {
        let steps = 40
        let lag = Self.trail(size)
        // The end of the cloth comes in during the second half, with the same slack in it.
        let end = progress <= 1 ? -size.width : -lag * 0.35 + (size.width + lag * 0.7) * (progress - 1)
        func wave(_ y: CGFloat) -> CGFloat { sin(y / size.height * 9 + progress * 7) * 13 }
        func lead(_ y: CGFloat) -> CGFloat {
            let away = abs(y - neck.y) / size.height
            return neck.x - lag * pow(away / 0.62, 0.62) + wave(y) * min(away * 5, 1)
        }
        func tail(_ y: CGFloat) -> CGFloat { end + lag * 0.35 * sin(y / size.height * .pi) + wave(y) * 1.4 }
        var cloth = Path()
        cloth.move(to: CGPoint(x: lead(0), y: 0))
        for step in 1...steps { let y = size.height * CGFloat(step) / CGFloat(steps); cloth.addLine(to: CGPoint(x: lead(y), y: y)) }
        for step in (0...steps).reversed() { let y = size.height * CGFloat(step) / CGFloat(steps); cloth.addLine(to: CGPoint(x: min(tail(y), lead(y)), y: y)) }
        cloth.closeSubpath()
        canvas.fill(cloth, with: .color(Theme.cloth))
        canvas.clip(to: cloth)
        // The dots and the folds travel with the cloth.
        let drift = neck.x * 0.5 + size.width * max(progress - 1, 0)
        let gap: CGFloat = 46
        for row in 0...Int(size.height / gap * 1.3) {
            for column in -2...Int(size.width / gap) + 2 {
                let x = CGFloat(column) * gap + (row.isMultiple(of: 2) ? 0 : gap / 2) + drift.truncatingRemainder(dividingBy: gap)
                let y = CGFloat(row) * gap * 0.8 + wave(x) * 0.5
                canvas.fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 5, width: 10, height: 10)), with: .color(.white.opacity(0.92)))
            }
        }
        for fold in 0..<4 {
            var line = Path()
            let base = CGFloat(fold) * size.width * 0.36 - size.width * 0.2 + (drift * 1.3).truncatingRemainder(dividingBy: size.width * 0.36)
            line.move(to: CGPoint(x: base, y: -40))
            line.addCurve(to: CGPoint(x: base - 60, y: size.height + 40),
                          control1: CGPoint(x: base + 90, y: size.height * 0.3), control2: CGPoint(x: base - 110, y: size.height * 0.7))
            canvas.stroke(line, with: .color(Theme.clothFold.opacity(0.35)), lineWidth: 26)
        }
    }
}
