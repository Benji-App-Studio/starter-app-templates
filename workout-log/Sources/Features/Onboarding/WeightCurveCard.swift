import SwiftUI

/// Your weight: a smooth curve from today's weight to the target, with both ends labelled.
/// Flat when the target is the current weight.
struct WeightCurveCard: View {
    let profile: Profile
    let units: WeightUnit

    var body: some View {
        let change = OnboardingWeightChange(currentKg: profile.weightKg, targetKg: profile.targetKg)
        let points = Self.points(change)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(OnboardingConfig.weightTitle)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            DrawOnAppear { drawn in
                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        SmoothCurve(points: points, closed: true)
                            .fill(LinearGradient(colors: [Theme.accentTint, .clear], startPoint: .top, endPoint: .bottom))
                            .opacity(drawn)
                        SmoothCurve(points: points)
                            .trim(from: 0, to: drawn)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.chart, lineCap: .round))
                        dot(points[0], in: proxy.size, tint: Theme.muted)
                        dot(points[points.count - 1], in: proxy.size, tint: Theme.accent)
                            .opacity(drawn)
                    }
                }
            }
            .frame(height: Theme.Size.chart)
            HStack(alignment: .top) {
                label(OnboardingConfig.today, Formats.weight(profile.weightKg, units), alignment: .leading)
                Spacer()
                label(NutritionMath.goalDate(profile).formatted(.dateTime.month(.abbreviated).day()),
                      Formats.weight(profile.targetKg, units), alignment: .trailing)
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .combine)
    }

    /// Down for a loss, up for a gain, level when steady; inset so the end dots are not clipped.
    private static func points(_ change: OnboardingWeightChange) -> [CGPoint] {
        let start = change.isSteady ? 0.5 : change.isLoss ? 0.15 : 0.85
        let end = change.isSteady ? 0.5 : 1 - start
        let mid = (start + end) / 2
        return [CGPoint(x: 0.04, y: start), CGPoint(x: 0.35, y: start + (mid - start) * 0.4),
                CGPoint(x: 0.65, y: end - (end - mid) * 0.4), CGPoint(x: 0.96, y: end)]
    }

    private func dot(_ point: CGPoint, in size: CGSize, tint: Color) -> some View {
        Circle()
            .fill(tint)
            .frame(width: Theme.Size.chartDot, height: Theme.Size.chartDot)
            .position(SmoothCurve.position(point, in: size))
    }

    private func label(_ title: String, _ value: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Theme.Spacing.hair) {
            Text(title)
                .font(Theme.Typeface.axis)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
        }
    }
}
