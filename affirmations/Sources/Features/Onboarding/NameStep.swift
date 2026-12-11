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
                    .frame(minHeight: Theme.Size.optionRow)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(isFocused ? Theme.action : Theme.hairline, lineWidth: isFocused ? 1.5 : 1)
                    }
                    .animation(Motion.quick, value: isFocused)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .onAppear { isFocused = true }
    }
}
