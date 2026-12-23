import SwiftUI

/// The value page: a large sample quiz (a tinted title panel, then each statement on its own card
/// with big True and False answers), the "Find tests you liked on the Tests page" hint, and the promise.
struct ValueStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.next, action: next) {
            VStack(spacing: Theme.Spacing.sm) {
                Text(OnboardingConfig.valueTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.plum)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.lg)
                    .padding(.horizontal, Theme.Spacing.md)
                    .background(Theme.plumTint, in: .rect(cornerRadius: Theme.Radius.sheet - 4))
                    .padding(.horizontal, Theme.Spacing.md)
                ForEach(Array(OnboardingConfig.valueRows.enumerated()), id: \.element.statement) { offset, row in
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(row.statement)
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                        answer("True", on: row.answer)
                        answer("False", on: !row.answer)
                    }
                    .padding(Theme.Spacing.sm)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
                    .shadow(color: Theme.shadow, radius: 8, y: 3)
                    .opacity(1 - Double(offset) * 0.22)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("A sample test with true or false answers")
            hint
                .padding(.top, Theme.Spacing.sm)
            OnboardingTitle(title: OnboardingConfig.valueHeadline)
        }
    }

    /// "Find tests you liked on the [Tests] page", with the Tests tab drawn inline.
    private var hint: some View {
        HStack(spacing: Theme.Spacing.xxs + 2) {
            Text("Find tests you liked on the")
            Label("Tests", systemImage: "square.grid.2x2.fill")
                .foregroundStyle(Theme.Tint.roseInk)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, 3)
                .background(Theme.card, in: .capsule)
            Text("page")
        }
        .font(Theme.Typeface.tiny)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs - 2)
        .background(Theme.fill, in: .capsule)
        .accessibilityElement(children: .combine)
    }

    private func answer(_ text: String, on: Bool) -> some View {
        Text(text)
            .font(Theme.Typeface.label)
            .foregroundStyle(on ? Theme.onPlum : Theme.ink)
            .frame(width: Theme.Size.answerButton.width, height: Theme.Size.answerButton.height)
            .background(on ? Theme.plum : Theme.fill, in: .rect(cornerRadius: Theme.Radius.control))
    }
}
