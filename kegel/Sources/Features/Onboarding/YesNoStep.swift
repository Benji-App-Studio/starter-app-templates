import SwiftUI

/// A yes/no question as two big tiles: a red cross and a green check.
struct YesNoStep: View {
    let question: OnboardingQuestion
    let selection: Set<String>
    let onPick: (OnboardingOption) -> Void

    var body: some View {
        StepScaffold {
            StepHeader(title: question.title, subtitle: question.subtitle)
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(question.options) { option in
                    tile(option)
                }
            }
            if let note = question.note {
                InfoNote(text: note)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tile(_ option: OnboardingOption) -> some View {
        let isSelected = selection.contains(option.id)
        let tint = option.id == "yes" ? Theme.positive : Theme.negative
        return Button { onPick(option) } label: {
            VStack(spacing: Theme.Spacing.sm) {
                Image(systemName: option.symbol ?? "circle")
                    .font(.system(.largeTitle).weight(.bold))
                    .foregroundStyle(isSelected ? Theme.onAccent : tint)
                    .accessibilityHidden(true)
                Text(option.label)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.answerTile)
            .background(isSelected ? tint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
