import SwiftUI

/// Good-hands chart: a steady line that comes down and holds next to a dashed quick fix that dips
/// and rebounds. Shape only, no numbers: it illustrates the idea, it does not report results.
struct ComparisonChart: View {
    @Environment(\.pageHeight) private var pageHeight
    private static let steady = [CGPoint(x: 0, y: 0.2), CGPoint(x: 0.3, y: 0.3), CGPoint(x: 0.6, y: 0.68),
                                 CGPoint(x: 0.85, y: 0.8), CGPoint(x: 1, y: 0.82)]
    private static let quick = [CGPoint(x: 0, y: 0.2), CGPoint(x: 0.28, y: 0.55), CGPoint(x: 0.45, y: 0.76),
                                CGPoint(x: 0.7, y: 0.55), CGPoint(x: 1, y: 0.05)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(OnboardingConfig.goodHandsChartTitle)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            DrawOnAppear { drawn in
                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        SmoothCurve(points: Self.steady, closed: true)
                            .fill(LinearGradient(colors: [Theme.accentTint, .clear], startPoint: .top, endPoint: .bottom))
                            .opacity(drawn)
                        SmoothCurve(points: Self.quick)
                            .trim(from: 0, to: drawn)
                            .stroke(Theme.muted, style: StrokeStyle(lineWidth: Theme.Line.chart, lineCap: .round, dash: Theme.Line.dash))
                        SmoothCurve(points: Self.steady)
                            .trim(from: 0, to: drawn)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.chart, lineCap: .round))
                        dot(Self.steady[0], in: proxy.size, tint: Theme.accent)
                        dot(Self.steady[Self.steady.count - 1], in: proxy.size, tint: Theme.accent).opacity(drawn)
                        dot(Self.quick[Self.quick.count - 1], in: proxy.size, tint: Theme.muted).opacity(drawn)
                        Text(OnboardingConfig.goodHandsQuick)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, Theme.Spacing.section)
                        Text(OnboardingConfig.goodHandsSteady)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.accent)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                            .padding([.leading, .bottom], Theme.Spacing.md)
                    }
                }
            }
            .frame(height: min(Theme.Size.chart, pageHeight * Theme.Size.chartShare))
            Divider().overlay(Theme.hairline)
            HStack {
                Text(OnboardingConfig.goodHandsStart)
                Spacer()
                Text(OnboardingConfig.goodHandsEnd)
            }
            .font(Theme.Typeface.axis)
            .foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(OnboardingConfig.goodHandsChartLabel)
    }

    private func dot(_ point: CGPoint, in size: CGSize, tint: Color) -> some View {
        Circle()
            .fill(tint)
            .frame(width: Theme.Size.chartDot, height: Theme.Size.chartDot)
            .position(SmoothCurve.position(point, in: size))
    }
}
