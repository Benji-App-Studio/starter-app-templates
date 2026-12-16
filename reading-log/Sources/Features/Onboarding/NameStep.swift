import SwiftUI

/// Quill introduces itself and asks for a name. Skip leaves it empty; the app then says "reader".
struct NameStep: View {
    let step: OnboardingStep
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @FocusState private var isTyping: Bool

    var body: some View {
        @Bindable var model = model
        StepScaffold {
            // The art folds away while the keyboard is up, so the field stays clear of Continue.
            if !isTyping {
                Mascot(pose: .clipboard, size: Theme.Size.stepArt, breathes: true)
                    .transition(.opacity)
            }
            Text(step.text)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                .accessibilityAddTraits(.isHeader)
            TextField("Your name", text: $model.name)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isTyping)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.primaryButton)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(isTyping ? Theme.accent : Theme.hairline,
                                      lineWidth: isTyping ? Theme.Stroke.selected : Theme.Stroke.hairline)
                }
                .onSubmit(finish)
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !trimmed.isEmpty, action: finish)
        }
        .animation(Motion.quick, value: isTyping)
    }

    private var trimmed: String { model.name.trimmingCharacters(in: .whitespaces) }

    private func finish() {
        guard !trimmed.isEmpty else { return }
        model.name = trimmed
        isTyping = false
        onNext()
    }
}
