import SwiftUI

/// Dozy tired today, rested in a week: two overlapping tilted cards with a gold arrow and sparkles.
struct BeforeAfterStep: View {
    let step: OnboardingStep

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            StepHeader(step: step)
            GeometryReader { proxy in
                let width = proxy.size.width
                ZStack {
                    BeforeAfterCard(
                        image: "dozy-tired", caption: "You today",
                        colors: Theme.todayCard, tilt: -3
                    )
                    .frame(width: width * 0.5, height: width * 0.62)
                    .position(x: width * 0.28, y: width * 0.62)

                    BeforeAfterCard(
                        image: "dozy-rested", caption: "You in a week",
                        colors: Theme.weekCard, tilt: 3
                    )
                    .frame(width: width * 0.54, height: width * 0.7)
                    .position(x: width * 0.72, y: width * 0.4)

                    Image(systemName: "arrow.turn.up.right")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Theme.moon)
                        .position(x: width * 0.47, y: width * 0.3)
                        .accessibilityHidden(true)
                    ForEach(Array(sparkles(width).enumerated()), id: \.offset) { _, spark in
                        Image(systemName: "sparkle")
                            .font(.system(size: spark.size))
                            .foregroundStyle(Theme.moon)
                            .position(spark.point)
                            .accessibilityHidden(true)
                    }
                }
            }
            .aspectRatio(1.05, contentMode: .fit)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .padding(.top, Theme.Spacing.lg)
    }

    private func sparkles(_ width: CGFloat) -> [(point: CGPoint, size: CGFloat)] {
        [
            (CGPoint(x: width * 0.08, y: width * 0.12), 16),
            (CGPoint(x: width * 0.22, y: width * 0.26), 22),
            (CGPoint(x: width * 0.96, y: width * 0.06), 26),
            (CGPoint(x: width * 0.93, y: width * 0.86), 18),
        ]
    }
}
