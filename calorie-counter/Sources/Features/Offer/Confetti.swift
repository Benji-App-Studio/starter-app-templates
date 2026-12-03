import SwiftUI

/// A one-off burst of round confetti dots falling from above, drawn in a Canvas. Off under Reduce Motion.
struct Confetti: View {
    var count = 70
    @State private var start = Date.now
    @State private var pieces: [Piece] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    struct Piece {
        let x: Double
        let speed: Double
        let drift: Double
        let size: Double
        let color: Color
        let delay: Double
    }

    private static let colors: [Color] = [Theme.leaf, Theme.protein, Theme.sunny, Theme.sky, Theme.fat, Theme.accent]

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let t = timeline.date.timeIntervalSince(start)
                    for piece in pieces {
                        let local = t - piece.delay
                        guard local > 0 else { continue }
                        let y = -20 + local * piece.speed * size.height / 3
                        guard y < size.height + 20 else { continue }
                        let x = piece.x * size.width + sin(local * 2 + piece.drift) * 18
                        let opacity = max(0, 1 - local / 4)
                        context.opacity = opacity
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: piece.size, height: piece.size)), with: .color(piece.color))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                start = .now
                pieces = (0..<count).map { _ in
                    Piece(x: .random(in: 0...1), speed: .random(in: 0.8...1.6), drift: .random(in: 0...6),
                          size: .random(in: 6...14), color: Self.colors.randomElement() ?? Theme.accent,
                          delay: .random(in: 0...0.6))
                }
            }
        }
    }
}
