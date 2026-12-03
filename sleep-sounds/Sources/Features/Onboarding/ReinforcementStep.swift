import SwiftUI

/// "Don't worry, we're here to help": a curve that draws itself from day 1 to day 7.
struct ReinforcementStep: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            Text(step.title)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.onSky)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.sm) {
                SleepCurve()
                    .trim(from: 0, to: drawn)
                    .stroke(Theme.moon, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(height: 160)
                    .overlay(alignment: .topTrailing) {
                        Text("Your sleep in 7 days")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.skyTop)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.onSky, in: .capsule)
                            .offset(y: -Theme.Spacing.md)
                            .opacity(drawn)
                    }
                HStack {
                    Text("Day 1")
                    Spacer()
                    Text("Day 3")
                    Spacer()
                    Text("Day 7")
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onSkySecondary)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.card))
            // A fixed-height drawing: its labels stop growing so the tag never covers the curve.
            // VoiceOver reads the whole chart as one label.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("A chart of sleep rising from day 1 to day 7")
            Text(step.body)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.onSkySecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear {
            withAnimation(Motion.animation(Motion.build, reduceMotion: reduceMotion)) { drawn = 1 }
        }
    }
}
