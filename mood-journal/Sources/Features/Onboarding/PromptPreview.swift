import SwiftUI

/// The daily prompt the `focus` answer sets, shown as it will appear, so the choice shows its effect.
struct PromptPreview: View {
    let answer: String?

    var body: some View {
        let prompt = JournalConfig.prompt(forFocus: answer)
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(answer == nil ? "A daily prompt" : "Your daily prompt")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Text(prompt.placeholder(for: prompt.defaultKind))
                .font(Theme.Typeface.prompt)
                .foregroundStyle(answer == nil ? Theme.muted : Theme.ink)
                .contentTransition(.opacity)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, Theme.Spacing.md)
        .overlay(alignment: .leading) {
            Capsule()
                .fill(Theme.accent)
                .frame(width: Theme.Size.progressHeight)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(Motion.step, value: answer)
        .accessibilityElement(children: .combine)
    }
}
