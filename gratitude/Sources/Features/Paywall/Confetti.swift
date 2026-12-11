import SwiftUI

/// One fall of paper confetti over about three seconds. With Reduce Motion the pieces sit still.
struct Confetti: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now
    private let pieces = ConfettiPiece.make(count: 70)
    private static let duration: Double = 3.2

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let elapsed = reduceMotion ? 0.55 * Self.duration : context.date.timeIntervalSince(start)
            Canvas { graphics, size in
                guard elapsed < Self.duration + 1 else { return }
                for piece in pieces {
                    let t = max(0, elapsed - piece.delay)
                    let progress = min(t / Self.duration, 1)
                    let y = -20 + (size.height + 40) * progress * piece.speed
                    let x = size.width * piece.x + sin(t * piece.sway) * 18
                    let fade = progress > 0.85 ? (1 - progress) / 0.15 : 1
                    var context = graphics
                    context.opacity = reduceMotion ? 0.9 : fade
                    context.translateBy(x: x, y: y)
                    context.rotate(by: .degrees(piece.spin * t * 120))
                    let rect = CGRect(x: -piece.size / 2, y: -piece.size / 4, width: piece.size, height: piece.size / 2)
                    context.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(piece.color))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct ConfettiPiece {
    let x: Double
    let delay: Double
    let speed: Double
    let sway: Double
    let spin: Double
    let size: Double
    let color: Color

    /// A fixed scatter so the burst looks the same each time and Reduce Motion shows a calm frame.
    static func make(count: Int) -> [ConfettiPiece] {
        let colors: [Color] = [Theme.accent, Theme.flame, Theme.success, Color(hex: 0xF2B8C6), Color(hex: 0xF6D776), Color(hex: 0x9CC9F0)]
        var seed: UInt64 = 0x5EED
        func next() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 33) / Double(1 << 31)
        }
        return (0..<count).map { index in
            ConfettiPiece(
                x: next(),
                delay: next() * 0.8,
                speed: 0.8 + next() * 0.5,
                sway: 1.5 + next() * 2.5,
                spin: next() > 0.5 ? 1 : -1,
                size: 8 + next() * 6,
                color: colors[index % colors.count]
            )
        }
    }
}
