import SwiftUI

/// "The improvement journey": a strength line over twelve weeks that draws in once. Illustrative,
/// and labelled as such.
struct JourneyChart: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    /// Week and strength (0–1) points of the illustrative curve.
    private let points: [(week: Double, value: Double)] = [(0, 0.2), (2, 0.38), (4, 0.55), (6, 0.68), (8, 0.8), (10, 0.87), (12, 0.9)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Your pelvic floor journey")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
            Text("An illustration of how strength can build when you train most days. Everyone is different.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            GeometryReader { proxy in
                let size = proxy.size
                ZStack(alignment: .topLeading) {
                    ForEach([0.25, 0.5, 0.75], id: \.self) { level in
                        Path { path in
                            let y = size.height * (1 - level)
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: size.width, y: y))
                        }
                        .stroke(Theme.hairline, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    }
                    area(in: size)
                        .fill(LinearGradient(colors: [Theme.accent.opacity(0.35), Theme.accent.opacity(0)],
                                             startPoint: .top, endPoint: .bottom))
                        .opacity(drawn ? 1 : 0)
                    line(in: size)
                        .trim(from: 0, to: drawn ? 1 : 0)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    Circle()
                        .fill(Theme.positive)
                        .frame(width: Theme.Spacing.sm, height: Theme.Spacing.sm)
                        .position(point(points[points.count - 1], in: size))
                        .opacity(drawn ? 1 : 0)
                }
            }
            .frame(height: Theme.Size.chart)
            HStack {
                ForEach(["Week 1", "Week 4", "Week 8", "Week 12"], id: \.self) { label in
                    Text(label)
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                    if label != "Week 12" { Spacer() }
                }
            }
            .dynamicTypeSize(...Theme.illustrationTypeLimit)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Illustrative chart: pelvic floor strength rising from low in week 1 to high by week 12 with regular training.")
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)?.delay(Motion.drawDelay)) { drawn = true }
        }
    }

    private func point(_ item: (week: Double, value: Double), in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * item.week / 12, y: size.height * (1 - item.value))
    }

    private func line(in size: CGSize) -> Path {
        Path { path in
            for (index, item) in points.enumerated() {
                let p = point(item, in: size)
                if index == 0 { path.move(to: p) } else { path.addLine(to: p) }
            }
        }
    }

    private func area(in size: CGSize) -> Path {
        var path = line(in: size)
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.addLine(to: CGPoint(x: 0, y: size.height))
        path.closeSubpath()
        return path
    }
}
