import SwiftUI

/// A small card hopping along a line of days. The hops grow with the gaps. Progress 0 to 1 draws them.
struct RepetitionHops: View, Animatable {
    let labels: [String]
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let points = places(width: proxy.size.width, base: proxy.size.height - 30)
            let done = progress * Double(labels.count)
            ZStack(alignment: .topLeading) {
                Capsule()
                    .fill(Theme.field)
                    .frame(width: proxy.size.width, height: 4)
                    .offset(y: proxy.size.height - 32)
                ForEach(labels.indices, id: \.self) { hop in
                    path(from: points[hop], to: points[hop + 1])
                        .trim(from: 0, to: min(1, max(0, done - Double(hop))))
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                }
                ForEach(points.indices, id: \.self) { index in
                    let isReached = done >= Double(index)
                    Circle()
                        .fill(isReached ? Theme.accent : Theme.muted.opacity(0.5))
                        .frame(width: 11, height: 11)
                        .position(points[index])
                    Text(index == 0 ? "Today" : labels[index - 1])
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(isReached ? Theme.ink : Theme.muted)
                        .fixedSize()
                        .position(x: points[index].x, y: points[index].y + 21)
                }
                card(at: position(done, points: points))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Reviews after \(labels.formatted())")
    }

    /// The first and last day sit inside the margins; the steps between them grow.
    private func places(width: CGFloat, base: CGFloat) -> [CGPoint] {
        let weights = labels.indices.map { 1 + CGFloat($0) * 0.34 }
        let total = weights.reduce(0, +)
        var x: CGFloat = 20
        return [CGPoint(x: x, y: base)] + weights.map { weight in
            x += (width - 44) * weight / total
            return CGPoint(x: x, y: base)
        }
    }

    private func height(_ from: CGPoint, _ to: CGPoint) -> CGFloat { (to.x - from.x) * 1.25 }

    private func path(from: CGPoint, to: CGPoint) -> Path {
        Path { path in
            path.move(to: from)
            path.addQuadCurve(to: to, control: CGPoint(x: (from.x + to.x) / 2, y: from.y - height(from, to) * 2 * 0.5))
        }
    }

    private func position(_ done: Double, points: [CGPoint]) -> CGPoint {
        let hop = min(labels.count - 1, Int(done))
        let time = CGFloat(min(1, done - Double(hop)))
        let (from, to) = (points[hop], points[hop + 1])
        return CGPoint(x: from.x + (to.x - from.x) * time, y: from.y - height(from, to) * 2 * time * (1 - time))
    }

    private func card(at point: CGPoint) -> some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(Theme.paper)
            .overlay { RoundedRectangle(cornerRadius: 5).strokeBorder(Theme.accent, lineWidth: 2) }
            .frame(width: 25, height: 33)
            .position(x: point.x, y: point.y - 22)
    }
}
