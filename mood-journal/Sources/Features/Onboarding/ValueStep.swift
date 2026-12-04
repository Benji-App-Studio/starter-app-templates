import SwiftUI

/// The value page: a sample test card with true and false answers, then the promise.
struct ValueStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.next, action: next) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(OnboardingConfig.valueTitle)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                ForEach(OnboardingConfig.valueRows, id: \.statement) { row in
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(row.statement)
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        answer("True", on: row.answer)
                        answer("False", on: !row.answer)
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                }
            }
            .card(padding: Theme.Spacing.lg)
            .shadow(color: Theme.shadow, radius: 14, y: 6)
            .accessibilityElement(children: .combine)
            Label(OnboardingConfig.valuePill, systemImage: "heart.fill")
                .font(Theme.Typeface.captionBold)
                .foregroundStyle(Theme.Tint.roseInk)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Tint.rose, in: .capsule)
            Image("pip-search")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.valueHeadline)
        }
    }

    private func answer(_ text: String, on: Bool) -> some View {
        Text(text)
            .font(Theme.Typeface.captionBold)
            .foregroundStyle(on ? Theme.onPlum : Theme.secondary)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs + 2)
            .background(on ? Theme.plum : Theme.fill, in: .capsule)
    }
}
