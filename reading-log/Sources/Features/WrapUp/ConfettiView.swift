import SwiftUI

/// One short fall of paper confetti for a finished session. It plays once and removes itself.
/// With Reduce Motion on it is not shown at all.
struct ConfettiView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.palette) private var palette
    @State private var start = Date.now
    @State private var finished = false

    private static let pieces = 44
    private static let duration: Double = 2.4

    var body: some View {
        if !reduceMotion && !finished {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let time = timeline.date.timeIntervalSince(start)
                    let colors = [Theme.accent, Theme.gold, Theme.forest].map { $0.color(in: palette) }
                    for index in 0..<Self.pieces {
                        // A fixed pseudo-random spread per piece, so the fall is steady frame to frame.
                        let seed = Double(index)
                        let column = (sin(seed * 12.9898) * 43758.5453).truncatingRemainder(dividingBy: 1).magnitude
                        let delay = (sin(seed * 78.233) * 12543.123).truncatingRemainder(dividingBy: 1).magnitude * 0.5
                        let progress = min(max((time - delay) / (Self.duration - 0.5), 0), 1)
                        let x = column * size.width + sin(progress * 6 + seed) * 14
                        let y = -20 + progress * (size.height * 0.75)
                        var piece = context
                        piece.opacity = 1 - progress * progress
                        piece.translateBy(x: x, y: y)
                        piece.rotate(by: .radians(progress * 8 + seed))
                        piece.fill(Path(CGRect(x: -4, y: -6, width: 8, height: 12)), with: .color(colors[index % colors.count]))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task {
                try? await Task.sleep(for: .seconds(Self.duration))
                finished = true
            }
        }
    }
}
