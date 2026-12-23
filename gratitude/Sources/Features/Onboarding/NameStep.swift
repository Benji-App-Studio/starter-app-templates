import SwiftUI

/// Step 3: a first name. It titles the journal ("Maya's Journal") and greets the next steps.
struct NameStep: View {
    let next: () -> Void
    @Environment(AppModel.self) private var model
    @FocusState private var isFocused: Bool

    var body: some View {
        @Bindable var model = model
        StepLayout(title: OnboardingConfig.nameTitle) {
            ArtImage("art-hello", height: Theme.Size.smallArt + 40)
                .frame(maxWidth: .infinity)
            TextField(OnboardingConfig.namePlaceholder, text: $model.name)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .submitLabel(.continue)
                .focused($isFocused)
                .onSubmit(submit)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionRow)
                .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isFocused ? Theme.accent : .clear, lineWidth: 1.5)
                }
                .animation(Motion.quick, value: isFocused)
        } actions: {
            PrimaryButton(title: "Continue", isEnabled: !trimmed.isEmpty, action: submit)
            TextLinkButton(title: "Skip") {
                model.name = ""
                next()
            }
        }
        .onAppear { isFocused = model.name.isEmpty }
    }

    private var trimmed: String {
        model.name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func submit() {
        guard !trimmed.isEmpty else { return }
        model.name = trimmed
        isFocused = false
        next()
    }
}
