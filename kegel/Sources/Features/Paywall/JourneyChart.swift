import SwiftUI

/// "Your pelvic floor journey": a strength line over twelve weeks across three training phases,
/// tagged Today and Week 12, that draws in once. Illustrative, and labelled as such.
struct JourneyChart: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    /// Week and strength (0–1) points of the illustrative curve.
    private let points: [(week: Double, value: Double)] = [(0, 0.16), (2, 0.3), (4, 0.46), (6, 0.6), (8, 0.72), (10, 0.8), (12, 0.86)]
    /// The three phases of the plan and the week each one ends.
    private let phases: [(name: String, end: Double)] = [("Activate", 4), ("Strengthen", 8), ("Maintain", 12)]
    /// Room left round the plot so the end dot and its tag never touch the card edge.
    private let inset = Theme.Spacing.sm

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Your pelvic floor journey")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                Text("An illustration of how strength can build when you train most days. Everyone is different.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            plot
                .frame(height: Theme.Size.chart + Theme.Spacing.xl)
            HStack(spacing: 0) {
                ForEach(phases, id: \.name) { phase in
                    Text(phase.name)
                        .font(Theme.Typeface.small.weight(.semibold))
                        .foregroundStyle(phase.name == "Maintain" ? Theme.positive : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...Theme.illustrationTypeLimit)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Illustrative chart: pelvic floor strength rising from low today to high by week 12, through activate, strengthen and maintain phases.")
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)?.delay(Motion.drawDelay)) { drawn = true }
        }
    }

    private var plot: some View {
        GeometryReader { proxy in
            let size = CGSize(width: proxy.size.width - inset * 2, height: proxy.size.height - Theme.Spacing.xl)
            ZStack(alignment: .topLeading) {
                ForEach(Array(phases.enumerated()), id: \.offset) { index, phase in
                    let start = index == 0 ? 0 : phases[index - 1].end
                    Rectangle()
                        .fill(index == phases.count - 1 ? Theme.positive.opacity(0.08) : Theme.well.opacity(index == 0 ? 0 : 0.5))
                        .frame(width: size.width * (phase.end - start) / 12, height: size.height)
                        .offset(x: size.width * start / 12)
                    if index > 0 {
                        Path { path in
                            let x = size.width * start / 12
                            path.move(to: CGPoint(x: x, y: 0))
                            path.addLine(to: CGPoint(x: x, y: size.height))
                        }
                        .stroke(Theme.hairline, style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    }
                }
                area(in: size)
                    .fill(LinearGradient(colors: [Theme.accent.opacity(0.35), Theme.accent.opacity(0)],
                                         startPoint: .top, endPoint: .bottom))
                    .opacity(drawn ? 1 : 0)
                line(in: size)
                    .trim(from: 0, to: drawn ? 1 : 0)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                marker(at: points[0], in: size, tint: Theme.accent, label: "Today", alignment: .leading)
                marker(at: points[points.count - 1], in: size, tint: Theme.positive, label: "Week 12", alignment: .trailing)
                    .opacity(drawn ? 1 : 0)
            }
            .offset(x: inset, y: Theme.Spacing.xl)
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }

    /// A dot on the line with a small tag above it, kept inside the plot on its own side.
    private func marker(at item: (week: Double, value: Double), in size: CGSize, tint: Color, label: String,
                        alignment: HorizontalAlignment) -> some View {
        let p = point(item, in: size)
        return ZStack(alignment: .topLeading) {
            Circle()
                .fill(tint)
                .overlay { Circle().stroke(Theme.surface, lineWidth: 2) }
                .frame(width: Theme.Spacing.sm, height: Theme.Spacing.sm)
                .position(p)
            Text(label)
                .font(Theme.Typeface.badge)
                .foregroundStyle(tint == Theme.positive ? Theme.onPositive : Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xxs / 2)
                .background(tint, in: .capsule)
                .fixedSize()
                .frame(width: size.width, alignment: alignment == .leading ? .leading : .trailing)
                .offset(y: p.y - Theme.Spacing.xl - Theme.Spacing.xs)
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
