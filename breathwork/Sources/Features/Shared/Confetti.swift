import SwiftUI

/// A short fall of confetti in the dusk colours, once per `trigger` change. Hidden under Reduce Motion.
struct Confetti: View {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start: Date?

    private let colors: [Color] = [Theme.Dusk.coral, Theme.Dusk.peach, Theme.Dusk.lilac, .white, Color(rgb: 0xE0457B)]
    private let length = 2.2

    var body: some View {
        Group {
            if let start, !reduceMotion {
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        let elapsed = timeline.date.timeIntervalSince(start)
                        guard elapsed < length + 1 else { return }
                        for index in 0..<70 {
                            let seed = Double(index)
                            let x = (sin(seed * 12.9898) * 0.5 + 0.5) * size.width
                            let delay = (sin(seed * 4.1414) * 0.5 + 0.5) * 0.6
                            let t = max(0, elapsed - delay)
                            let y = -20 + t * (size.height * 0.45 + seed.truncatingRemainder(dividingBy: 7) * 18)
                            let sway = sin(t * 3 + seed) * 14
                            var piece = context
                            piece.opacity = max(0, 1 - max(0, elapsed - length))
                            piece.translateBy(x: x + sway, y: y)
                            piece.rotate(by: .radians(t * 4 + seed))
                            piece.fill(Path(CGRect(x: -4, y: -2.5, width: 8, height: 5)),
                                       with: .color(colors[index % colors.count]))
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) { _, new in
            if new > 0 { start = .now }
        }
    }
}
