import SwiftUI

/// What a repeat does: you hang a cloth on the first rope, and it is on the next ones already.
struct RepeatingLines: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            // Nine seconds: three ropes fill, rest, and are empty again.
            let time = reduceMotion ? 6 : timeline.date.timeIntervalSince(start).truncatingRemainder(dividingBy: 9)
            Canvas { context, size in
                for row in 0..<3 {
                    let y = 16 + CGFloat(row) * 50
                    let since = time - 0.5 - Double(row) * 0.75
                    let fall = min(max(since / 0.34, 0), 1)
                    let away = min(max((time - 8) / 0.6, 0), 1)
                    let bounce = since > 0.34 ? 6 * exp(-5 * (since - 0.34)) * cos((since - 0.34) * 14) : 0
                    let curve = RopeCurve(from: 9, to: size.width - 9, y: y, sag: 4 + 4 * fall * (1 - away) + bounce)
                    context.rope(curve.path(), travel: away * 120)
                    for x in [9, size.width - 9] { context.pulley(at: CGPoint(x: x, y: y), turn: .radians(away * 12)) }
                    context.draw(Text(["Mon", "Tue", "Wed"][row]).font(.system(.footnote, design: .rounded, weight: .semibold)).foregroundStyle(Theme.ink),
                                 at: CGPoint(x: 44, y: y + 20))
                    cloth(in: context, curve: curve, x: 78, width: size.width - 112, color: .sage,
                          lift: (1 - fall) * (row == 0 ? 90 : 26), shown: since > 0 ? 1 - away : 0, side: away * size.width)
                }
            }
        }
        .frame(height: 160)
        .dynamicTypeSize(.large)
        .accessibilityHidden(true)
    }

    private func cloth(in context: GraphicsContext, curve: RopeCurve, x: CGFloat, width: CGFloat, color: TaskColor,
                       lift: CGFloat, shown: Double, side: CGFloat) {
        guard shown > 0 else { return }
        let y = curve.height(at: x + width / 2) - lift
        let rect = CGRect(x: x - side, y: y, width: width, height: 33)
        let shape = Path(roundedRect: rect, cornerRadius: 5)
        context.fill(shape, with: .color(color.cloth))
        var inside = context
        inside.clip(to: shape)
        inside.fill(Path(CGRect(x: rect.minX, y: rect.maxY - 5, width: rect.width, height: 5)), with: .color(color.thread))
        context.draw(Text("\(Image(systemName: "figure.walk"))  Walk, 8:00").font(.system(.subheadline, design: .rounded, weight: .semibold)).foregroundStyle(Theme.ink),
                     at: CGPoint(x: rect.minX + 30, y: rect.midY), anchor: .leading)
        if lift < 1 {
            for part in [0.07, 0.93] { context.peg(at: CGPoint(x: rect.minX + width * part, y: y)) }
        }
    }
}
