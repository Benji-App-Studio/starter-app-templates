import SwiftUI

/// The habit curve: a line that draws itself once over four stages, from 7 days to 67+.
struct GraphStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepText(title: OnboardingConfig.graphTitle, message: OnboardingConfig.graphMessage)
                VStack(spacing: Theme.Spacing.sm) {
                    ZStack {
                        HabitCurve()
                            .fill(LinearGradient(colors: [Theme.accentSoft, .clear], startPoint: .top, endPoint: .bottom))
                            .opacity(drawn)
                        HabitCurve(closed: false)
                            .trim(from: 0, to: drawn)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.selection * 2, lineCap: .round))
                        HStack(spacing: 0) {
                            ForEach(OnboardingConfig.graphStages, id: \.self) { stage in
                                Text(stage)
                                    .font(Theme.Typeface.micro)
                                    .foregroundStyle(Theme.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                            }
                        }
                    }
                    .frame(height: Theme.Size.graphHeight)
                    HStack(spacing: 0) {
                        ForEach(OnboardingConfig.graphDays, id: \.self) { day in
                            Text(day)
                                .font(Theme.Typeface.captionStrong)
                                .foregroundStyle(Theme.ink)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .card()
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("A curve rising over 7, 21, 66 and 67 or more days: trigger, resistance, stabilization, automaticity.")
            }
            .padding(.top, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onAppear {
            withAnimation(reduceMotion ? nil : Motion.draw) { drawn = 1 }
        }
    }
}
