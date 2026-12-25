import SwiftUI

/// The green Getting Started card: the welcome quest's title, how much of it is done as a ring, and
/// Continue (opens the checklist) or, once every step is done, Claim.
struct WelcomeQuestCard: View {
    let steps: [Quest]
    let onContinue: () -> Void
    let onClaim: () -> Void

    private var done: Int { steps.count(where: \.isComplete) }
    private var fraction: Double { steps.isEmpty ? 0 : Double(done) / Double(steps.count) }
    private var isComplete: Bool { done == steps.count }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Welcome quest")
                    .font(Theme.Typeface.heading)
                Text(isComplete
                     ? "Every step done. Your bonus is waiting."
                     : "Finish your first day on \(AppConfig.name) and grab a bonus.")
                    .font(Theme.Typeface.body)
                    .opacity(Theme.Opacity.pressed)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.opacity)
            }
            Spacer(minLength: 0)
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                ProgressRing(value: fraction, tint: Theme.onAccent, lineWidth: Theme.Size.ringStrokeSmall) {
                    Text(fraction, format: .percent.precision(.fractionLength(0)))
                        .font(Theme.Typeface.badge)
                        .contentTransition(.numericText())
                        .minimumScaleFactor(Theme.Fit.number)
                }
                .frame(width: Theme.Size.ringSmall, height: Theme.Size.ringSmall)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(done) of \(steps.count) steps done")
                Spacer(minLength: Theme.Spacing.xs)
                PrimaryButton(
                    title: isComplete ? "Claim" : "Continue",
                    systemImage: isComplete ? "gift.fill" : nil,
                    face: Theme.surface, lip: Theme.hairline, ink: Theme.ink,
                    action: isComplete ? onClaim : onContinue
                )
                .fixedSize()
            }
        }
        .foregroundStyle(Theme.onAccent)
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.homeHeroCard, alignment: .topLeading)
        .background(Theme.success, in: .rect(cornerRadius: Theme.Radius.hero))
        .animation(Motion.step, value: isComplete)
    }
}
