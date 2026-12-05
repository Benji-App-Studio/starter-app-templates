import SwiftUI

struct LanguagesStep: View {
    @Environment(AppModel.self) private var model
    let next: () -> Void
    @State private var advancing = false

    var body: some View {
        OnboardingPage(title: "Pick your languages", message: "We'll line up a starter deck for it.") {
            EmptyView()
        } content: {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SectionLabel(text: "I speak")
                HStack(spacing: Theme.Spacing.sm) {
                    Text("🇬🇧").font(.title2)
                    Text("English").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Spacer()
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent).font(.title3)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 60)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .accessibilityElement(children: .combine)

                SectionLabel(text: "I want to learn").padding(.top, Theme.Spacing.xs)
                ForEach(OnboardingConfig.languages) { language in
                    OptionRow(option: language, isSelected: model.answer("language") == language.id) {
                        pick(language.id)
                    }
                }
            }
        }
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
