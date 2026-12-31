import SwiftUI

/// Potential chart: a curve that starts slow, flattens for a week, then climbs to a flag at 30 days.
/// An illustration of momentum, not a forecast, so it carries no numbers.
struct RateChart: View {
    @Environment(\.pageHeight) private var pageHeight
    private static let points = [CGPoint(x: 0, y: 0.82), CGPoint(x: 0.18, y: 0.62), CGPoint(x: 0.4, y: 0.58),
                                 CGPoint(x: 0.7, y: 0.25), CGPoint(x: 1, y: 0.06)]
    private static let marks = [0, 2, 4]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(OnboardingConfig.potentialTitle)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            DrawOnAppear { drawn in
                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        SmoothCurve(points: Self.points, closed: true)
                            .fill(LinearGradient(colors: [Theme.accentTint, .clear], startPoint: .top, endPoint: .bottom))
                            .opacity(drawn)
                        SmoothCurve(points: Self.points)
                            .trim(from: 0, to: drawn)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.chart, lineCap: .round))
                        ForEach(Self.marks, id: \.self) { index in
                            marker(index, in: proxy.size)
                                .opacity(drawn)
                        }
                    }
                }
            }
            .frame(height: min(Theme.Size.chart, pageHeight * Theme.Size.chartShare))
            Divider().overlay(Theme.hairline)
            // Each label sits under its marker: the week mark centred on the dot, the end mark
            // flush right under the flag so it never runs past the card.
            GeometryReader { proxy in
                Text(OnboardingConfig.potentialStart)
                    .fixedSize()
                    .position(x: proxy.size.width * Self.points[Self.marks[1]].x, y: proxy.size.height / 2)
                Text(OnboardingConfig.potentialEnd)
                    .fixedSize()
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .trailing)
            }
            .frame(height: Theme.Size.chartAxis)
            .font(Theme.Typeface.axis)
            .foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(OnboardingConfig.potentialChartLabel)
    }

    @ViewBuilder private func marker(_ index: Int, in size: CGSize) -> some View {
        let point = SmoothCurve.position(Self.points[index], in: size)
        Path { path in
            path.move(to: point)
            path.addLine(to: CGPoint(x: point.x, y: size.height))
        }
        .stroke(Theme.accent.opacity(Theme.Opacity.disabled), style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
        if index == Self.points.count - 1 {
            Image(systemName: "flag.fill")
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .font(Theme.Icon.cell)
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.chartFlag, height: Theme.Size.chartFlag)
                .background(Theme.accent, in: .circle)
                .position(point)
        } else {
            Circle()
                .fill(Theme.accent)
                .frame(width: Theme.Size.chartDot, height: Theme.Size.chartDot)
                .position(point)
        }
    }
}
