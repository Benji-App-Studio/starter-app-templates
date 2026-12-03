import SwiftUI

/// "Based on our prediction, you'll be X by <date>". Shown four times; each update lands a little sooner.
struct PredictionStep: View {
    let context: QuizContext
    let update: Int

    private var answers: QuizAnswers { context.values }
    private var date: Date { Prediction.goalDate(answers, update: update) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                Text("Based on our prediction")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Text(Prediction.headline(answers))
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.xs) {
                    SplitFlapTile(text: date.formatted(.dateTime.month(.wide)))
                    SplitFlapTile(text: date.formatted(.dateTime.day()))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(date.formatted(date: .long, time: .omitted))
                Text("And keep the results for good!")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.body)
                if let weight = answers.weightKg, let target = answers.targetKg, answers.goal.asksTargetWeight {
                    PredictionChart(start: answers.weightText(weight), end: answers.weightText(target),
                                    endMonth: date.formatted(.dateTime.month(.wide)), falling: target < weight)
                        .padding(.top, Theme.Spacing.sm)
                } else {
                    Art("spot-trophy", height: 160)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                TickLine(text: update == 0 ? "Based on your unique profile" : "Updated with your answers")
                TickLine(text: Prediction.monthLine(answers, update: update))
                Text(update == 0
                     ? "The next questions help us find out if you can get there sooner!"
                     : "Your plan is shaped around you. This is an estimate from your pace; results vary.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Button("Continue", action: context.next)
                    .buttonStyle(.primary)
                    .padding(.top, Theme.Spacing.xs)
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.surface, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
            .background(alignment: .bottom) { Theme.surface.frame(height: 40).offset(y: 40).ignoresSafeArea() }
        }
        .background(CloudBackdrop())
    }
}
