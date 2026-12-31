import SwiftUI

/// Paper bits that fall once across the screen. With Reduce Motion they are left out entirely.
struct ConfettiView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now
    @State private var isOver = false

    private static let colors: [Color] = [Theme.accent, Theme.mint, Theme.caramel, Theme.skyInk]
    private static let count = 60
    private static let duration: Double = 2.6

    var body: some View {
        if !reduceMotion, !isOver {
            TimelineView(.animation) { context in
                Canvas { canvas, size in
                    let elapsed = context.date.timeIntervalSince(start)
                    guard elapsed < Self.duration else { return }
                    for index in 0..<Self.count {
                        let seed = Double(index)
                        let x = (seed * 73).truncatingRemainder(dividingBy: 100) / 100 * size.width
                        let speed = 0.6 + (seed * 37).truncatingRemainder(dividingBy: 40) / 100
                        let y = -20 + elapsed * speed * size.height * 0.6
                        let sway = sin(elapsed * 3 + seed) * 18
                        let rect = CGRect(x: x + sway, y: y, width: 8, height: 12)
                        let fade = max(0, 1 - elapsed / Self.duration)
                        canvas.opacity = fade
                        canvas.fill(Path(roundedRect: rect, cornerRadius: 2),
                                    with: .color(Self.colors[index % Self.colors.count]))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task {
                start = .now
                try? await Task.sleep(for: .seconds(Self.duration))
                isOver = true
            }
        }
    }
}
