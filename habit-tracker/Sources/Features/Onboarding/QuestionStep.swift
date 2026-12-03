import SwiftUI

/// A quiz question: option cards that check on tap. Single choice swaps the pick; multiple adds.
struct QuestionStep: View {
    let question: OnboardingQuestion
    @Binding var selection: Set<String>

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                StepText(title: question.title, message: question.multiple ? "Pick all that apply." : nil)
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(question.options, id: \.self) { option in
                        optionCard(option)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func optionCard(_ option: String) -> some View {
        let on = selection.contains(option)
        return Button {
            if question.multiple {
                if on { selection.remove(option) } else { selection.insert(option) }
            } else {
                selection = [option]
            }
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Text(option)
                    .font(Theme.Typeface.bodyStrong)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: Theme.Size.checkBadge))
                    .foregroundStyle(on ? Theme.accent : Theme.muted.opacity(0.6))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.primaryButton)
            .background(on ? Theme.accentTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).stroke(on ? Theme.accent : Theme.hairline, lineWidth: on ? Theme.Line.selection : Theme.Line.hairline))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
        .animation(Motion.quick, value: on)
    }
}
