import SwiftUI

/// "What should I call you?": a text field with a pencil. The keyboard opens once the page has arrived and
/// the pinned Next rides above it; Return moves on when a name is typed.
struct NameStep: View {
    @Bindable var flow: OnboardingFlow
    let onSubmit: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        QuestionPage(bubble: OnboardingConfig.nameBubble, title: OnboardingConfig.nameTitle, centers: false) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.sm) {
                    TextField(OnboardingConfig.namePlaceholder, text: $flow.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .textContentType(.givenName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .focused($focused)
                        .onSubmit(onSubmit)
                    Image(systemName: "pencil")
                        .font(Theme.Icon.bar)
                        .foregroundStyle(focused ? Theme.select : Theme.muted)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionRow)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.button))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.button)
                        .strokeBorder(focused ? Theme.select : Theme.hairline,
                                      lineWidth: focused ? Theme.Size.selectBorder : Theme.Line.hairline)
                }
                .animation(Motion.quick, value: focused)
                Text(OnboardingConfig.nameCaption)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .racked(2)
        }
        .task {
            try? await Task.sleep(for: Motion.beforeKeyboard)
            if !Task.isCancelled { focused = true }
        }
    }
}
