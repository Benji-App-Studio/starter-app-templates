import SwiftUI

/// A few crumbs that jump from a bite and fall on the plate. `bite` counts up; each change throws new ones.
struct CrumbBurst: View {
    let bite: Int
    /// Where the bite was, in the view's own space, 0...1.
    let origin: UnitPoint
    @State private var start = Date.distantPast
    @State private var from = UnitPoint.center

    private static let length = 0.9

    var body: some View {
        TimelineView(.animation(paused: start == .distantPast)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSince(start)
                guard t >= 0, t < Self.length else { return }
                for index in 0..<14 {
                    let seed = Double(index)
                    let turn = seed * 2.399 + Double(bite) * 0.9
                    let speed = size.width * (0.16 + 0.2 * (seed * 0.618).truncatingRemainder(dividingBy: 1))
                    let x = from.x * size.width + cos(turn) * speed * t
                    let y = from.y * size.height + sin(turn) * speed * t - size.height * 0.16 * t + size.height * 0.5 * t * t
                    let side = size.width * (0.014 + 0.012 * (seed * 0.414).truncatingRemainder(dividingBy: 1))
                    var one = context
                    one.opacity = min(1, (Self.length - t) * 4)
                    one.translateBy(x: x, y: y)
                    one.rotate(by: .radians(turn + t * 7))
                    let color = index.isMultiple(of: 4) ? DonutArt.carbs : index % 4 == 1 ? Color(hex: 0xFF9DB0) : Color(hex: 0xE8A456)
                    one.fill(Path(roundedRect: CGRect(x: -side / 2, y: -side / 2, width: side, height: side * 0.8), cornerRadius: side * 0.3), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: bite) {
            from = origin
            start = .now
        }
        .task(id: start) {
            guard start != .distantPast else { return }
            try? await Task.sleep(for: .seconds(Self.length + 0.1))
            if !Task.isCancelled { start = .distantPast }
        }
    }
}
