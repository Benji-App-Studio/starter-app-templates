import SwiftUI

/// "What should we call you?"
struct NameStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        @Bindable var flow = flow
        QuizPage(question: "What should we call you?", canContinue: flow.nameIsValid, onContinue: onContinue) {
            TextField("Your first name", text: $flow.draft.name)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .submitLabel(.continue)
                .focused($focused)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.md)
                .selectionOutline(focused)
                .onSubmit(submit)
                .onChange(of: flow.draft.name) { _, name in
                    if name.count > OnboardingFlow.nameLimit {
                        flow.draft.name = String(name.prefix(OnboardingFlow.nameLimit))
                    }
                }
        }
        .onAppear { focused = true }
    }

    private func submit() {
        if flow.nameIsValid { onContinue() }
    }
}
