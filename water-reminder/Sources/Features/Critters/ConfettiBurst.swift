import SwiftUI

/// A one-off shower of confetti, started by changing `trigger`. Draws nothing under Reduce Motion
/// or with Animations off.
struct ConfettiBurst: View {
    let trigger: Int
    var enabled = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start: Date?

    var body: some View {
        Group {
            if let start, enabled, !reduceMotion {
                TimelineView(.animation) { context in
                    let t = context.date.timeIntervalSince(start)
                    Canvas { canvas, size in
                        draw(in: &canvas, size: size, time: t)
                    }
                }
                .task(id: start) {
                    try? await Task.sleep(for: .seconds(Motion.confettiSeconds))
                    self.start = nil
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) { start = .now }
    }

    private func draw(in canvas: inout GraphicsContext, size: CGSize, time: Double) {
        let pieces = 70
        for index in 0..<pieces {
            let seed = Double(index) * 12.9898
            let random = { (offset: Double) in (sin(seed + offset) * 43758.5453).truncatingRemainder(dividingBy: 1).magnitude }
            let x = random(1) * size.width + sin(time * 2 + seed) * 18
            let fall = 160 + random(2) * 220
            let y = -20 + time * fall - random(3) * 120
            guard y < size.height + 20 else { continue }
            let color = Theme.confetti[index % Theme.confetti.count]
            let rect = CGRect(x: -4, y: -2.5, width: 8 + random(4) * 4, height: 5)
            var piece = canvas
            piece.translateBy(x: x, y: y)
            piece.rotate(by: .radians(time * (2 + random(5) * 4) + seed))
            piece.opacity = max(0, 1 - time / Motion.confettiSeconds * 0.6)
            piece.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(color))
        }
    }
}
