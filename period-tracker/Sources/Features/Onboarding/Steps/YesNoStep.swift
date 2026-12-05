import SwiftUI

/// A quiz question with two big round answers and an optional "I'm not sure" link. Tapping an
/// answer moves on straight away, as in the reference; the previous answer shows selected on Back.
struct YesNoStep: View {
    let title: String
    var subtitle: String?
    let pose: MascotPose
    let backdrop: Color
    let allowsNotSure: Bool
    let selected: String?
    let onAnswer: (String) -> Void

    var body: some View {
        StepScaffold {
            VStack(spacing: Theme.Spacing.xl) {
                StepTitle(title: title, subtitle: subtitle)
                Mascot(pose: pose, size: Theme.Size.stepArt)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.lg)
                    .background(backdrop, in: .rect(cornerRadius: Theme.Radius.card))
                HStack(spacing: Theme.Spacing.lg) {
                    RoundAnswer(title: "Yes", isSelected: selected == "yes") { onAnswer("yes") }
                    RoundAnswer(title: "No", isSelected: selected == "no") { onAnswer("no") }
                }
                if allowsNotSure {
                    Button("I'm not sure") { onAnswer("unsure") }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .underline()
                        .foregroundStyle(selected == "unsure" ? Theme.accent : Theme.violet)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
            }
        }
    }
}
