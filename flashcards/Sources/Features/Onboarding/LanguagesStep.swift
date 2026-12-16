import SwiftUI

/// "I speak" (English for now) and "I want to learn", the second list in a white tray.
struct LanguagesStep: View {
    @Environment(AppModel.self) private var model
    let next: () -> Void
    @State private var advancing = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Pick your languages")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.top, Theme.Spacing.section)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    caption("I speak…")
                    OptionRow(option: OnboardingOption(id: "english", label: "English", emoji: "🇬🇧"), isSelected: false, accessory: nil) {}
                        .allowsHitTesting(false)
                    caption("I want to learn…")
                        .padding(.top, Theme.Spacing.xs)
                    ForEach(OnboardingConfig.languages) { language in
                        OptionRow(option: language, isSelected: model.answer("language") == language.id) {
                            pick(language.id)
                        }
                    }
                }
                .padding(Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background {
                UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.tray, topTrailingRadius: Theme.Radius.tray)
                    .fill(Theme.surface)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
            .padding(.leading, Theme.Spacing.xxs)
            .accessibilityAddTraits(.isHeader)
    }

    private func pick(_ language: String) {
        guard !advancing else { return }
        advancing = true
        model.answers["language"] = language
        Task {
            try? await Task.sleep(for: .milliseconds(280))
            next()
        }
    }
}
