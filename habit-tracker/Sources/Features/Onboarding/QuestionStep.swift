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
                if let glyph = question.glyph(for: option) {
                    Text(glyph)
                        .font(Theme.Typeface.heading)
                        .frame(width: Theme.Size.checkBadge + Theme.Spacing.xxs)
                        .accessibilityHidden(true)
                }
                Text(option)
                    .font(Theme.Typeface.bodyMedium)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: on ? "checkmark.seal.fill" : "circle")
                    .font(.system(size: Theme.Size.checkBadge, weight: on ? .regular : .light))
                    .foregroundStyle(on ? Theme.success : Theme.muted.opacity(0.6))
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.primaryButton + Theme.Spacing.xs)
            .background(on ? Theme.accentTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(on ? Theme.accent : .clear, lineWidth: Theme.Line.selection))
            .shadow(color: on ? .clear : Theme.shadow.opacity(0.5), radius: 6, y: 2)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
        .animation(Motion.quick, value: on)
    }
}
