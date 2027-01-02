import SwiftUI

/// A small round bird that sits on the rope.
struct Bird: View {
    var looksLeading = false
    /// -1...1 moves the wing; 0 rests it on the back.
    var flap: Double = 0

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            var tail = Path()
            tail.move(to: CGPoint(x: w * 0.3, y: h * 0.5))
            tail.addLine(to: CGPoint(x: 0, y: h * 0.86))
            tail.addLine(to: CGPoint(x: w * 0.12, y: h * 0.95))
            tail.addLine(to: CGPoint(x: w * 0.46, y: h * 0.78))
            context.fill(tail, with: .color(Theme.birdWing))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.2, y: h * 0.26, width: w * 0.62, height: h * 0.66)),
                         with: .color(Theme.bird))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.46, y: h * 0.02, width: w * 0.42, height: h * 0.46)),
                         with: .color(Theme.bird))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.44, y: h * 0.42, width: w * 0.34, height: h * 0.44)),
                         with: .color(Theme.birdBelly))
            var wing = Path(ellipseIn: CGRect(x: w * 0.2, y: h * 0.4, width: w * 0.34, height: h * 0.34))
            if flap != 0 {
                wing = Path(ellipseIn: CGRect(x: w * 0.28, y: h * 0.45 - h * 0.5 * max(flap, 0), width: w * 0.3,
                                              height: h * (0.2 + 0.5 * abs(flap))))
            }
            context.fill(wing, with: .color(Theme.birdWing))
            var beak = Path()
            beak.move(to: CGPoint(x: w * 0.85, y: h * 0.2))
            beak.addLine(to: CGPoint(x: w, y: h * 0.27))
            beak.addLine(to: CGPoint(x: w * 0.85, y: h * 0.33))
            context.fill(beak, with: .color(Color(light: 0xE08A2E, dark: 0xF0A95A)))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.69, y: h * 0.16, width: 2.6, height: 2.6)),
                         with: .color(Color(light: 0x14162A, dark: 0x14162A)))
        }
        .scaleEffect(x: looksLeading ? -1 : 1)
    }
}
