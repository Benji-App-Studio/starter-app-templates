import SwiftUI

/// The name field. The keyboard opens with the step so the first tap is a letter.
struct NameStep: View {
    let step: OnboardingStep
    @Binding var name: String
    let onSubmit: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: step.title, subtitle: step.subtitle)
                TextField("Your name", text: $name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .textContentType(.givenName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.continue)
                    .focused($isFocused)
                    .onSubmit(onSubmit)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.formRow)
                    .fieldCard(isFocused: isFocused)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .onAppear { isFocused = true }
    }
}
