import SwiftUI

/// A white bed sheet on a rope, as large as the screen. `place` -1 is off to the right, 0 covers
/// everything, 1 is off to the left.
struct LinenSheet: View, Animatable {
    var place: CGFloat

    var animatableData: CGFloat {
        get { place }
        set { place = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            Canvas { context, size in
                let shift = -place * (size.width + 90)
                // Fast sheets lean back; a still one hangs straight.
                let lean = sin(min(abs(place), 1) * .pi) * 46 * (place < 0 ? 1 : -1)
                let y: CGFloat = 64
                var sheet = Path()
                sheet.move(to: CGPoint(x: shift - 30, y: y))
                sheet.addLine(to: CGPoint(x: shift + size.width + 30, y: y))
                sheet.addQuadCurve(to: CGPoint(x: shift + size.width + 30 + lean, y: size.height + 20),
                                   control: CGPoint(x: shift + size.width + 30 + lean * 0.2, y: size.height * 0.6))
                sheet.addLine(to: CGPoint(x: shift - 30 + lean, y: size.height + 20))
                sheet.addQuadCurve(to: CGPoint(x: shift - 30, y: y),
                                   control: CGPoint(x: shift - 30 + lean * 0.2, y: size.height * 0.6))
                // Above the rope the sheet lies double, so nothing of the page shows.
                sheet.addRect(CGRect(x: shift - 30, y: -10, width: size.width + 60, height: y + 12))
                context.fill(sheet, with: .color(Theme.linen))
                var folds = context
                folds.clip(to: sheet)
                // Soft folds: bands that are darkest in their middle.
                for index in 0..<6 {
                    let x = shift + size.width * (0.02 + 0.18 * CGFloat(index))
                    let wide = size.width * (index.isMultiple(of: 2) ? 0.1 : 0.07)
                    var fold = Path()
                    fold.move(to: CGPoint(x: x, y: y))
                    fold.addQuadCurve(to: CGPoint(x: x + lean, y: size.height + 20), control: CGPoint(x: x + lean * 0.2, y: size.height * 0.55))
                    fold.addLine(to: CGPoint(x: x + lean + wide, y: size.height + 20))
                    fold.addQuadCurve(to: CGPoint(x: x + wide, y: y), control: CGPoint(x: x + wide + lean * 0.2, y: size.height * 0.55))
                    folds.fill(fold, with: .linearGradient(Gradient(colors: [Theme.linenFold.opacity(0), Theme.linenFold.opacity(0.8), Theme.linenFold.opacity(0)]),
                                                           startPoint: CGPoint(x: x + lean / 2, y: 0), endPoint: CGPoint(x: x + lean / 2 + wide, y: 0)))
                }
                var rope = Path()
                rope.move(to: CGPoint(x: -10, y: y))
                rope.addLine(to: CGPoint(x: size.width + 10, y: y))
                context.rope(rope, travel: shift)
                for part in [0.08, 0.36, 0.64, 0.92] {
                    context.peg(at: CGPoint(x: shift + size.width * part, y: y))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
