import SwiftUI

/// One FAQ entry: the question opens to show its answer.
struct FAQRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let item: OnboardingFAQ
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button {
                withAnimation(reduceMotion ? nil : Motion.quick) { isOpen.toggle() }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(item.question)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.down")
                        .font(Theme.Icon.chevron)
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
            if isOpen {
                Text(item.answer)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xxs)
        .cardBackground()
        .sensoryFeedback(.selection, trigger: isOpen)
    }
}
