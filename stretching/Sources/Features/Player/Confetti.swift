import SwiftUI

/// A short fall of confetti in Lithe's colors. Under Reduce Motion nothing falls.
struct Confetti: View {
    let isActive: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    private let colors: [Color] = [Theme.Player.accent, Theme.bolt, Theme.done, Color(light: 0xF4A6C0, dark: 0xF4A6C0)]

    var body: some View {
        if isActive && !reduceMotion {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let elapsed = timeline.date.timeIntervalSince(start)
                    guard elapsed < Motion.confetti + 1 else { return }
                    for index in 0..<70 {
                        let seed = Double(index)
                        let x = (sin(seed * 12.9898) * 0.5 + 0.5) * size.width
                        let delay = (sin(seed * 4.1414) * 0.5 + 0.5) * 0.6
                        let t = max(0, elapsed - delay)
                        let y = -20 + t * (size.height * 0.45 + seed.truncatingRemainder(dividingBy: 7) * 18)
                        let sway = sin(t * 3 + seed) * 14
                        let fade = max(0, 1 - max(0, elapsed - Motion.confetti))
                        var piece = context
                        piece.opacity = fade
                        piece.translateBy(x: x + sway, y: y)
                        piece.rotate(by: .radians(t * 4 + seed))
                        piece.fill(Path(CGRect(x: -4, y: -2.5, width: 8, height: 5)), with: .color(colors[index % colors.count]))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { start = .now }
        }
    }
}
