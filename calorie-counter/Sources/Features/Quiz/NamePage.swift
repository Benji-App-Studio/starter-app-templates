import SwiftUI

/// The name, for the greeting on the plan and in the app. It can stay empty.
struct NamePage: View {
    @Binding var answers: QuizAnswers
    @Binding var isTyping: Bool
    let onNext: () -> Void
    @State private var name: String
    @FocusState private var isFocused: Bool

    init(answers: Binding<QuizAnswers>, isTyping: Binding<Bool>, onNext: @escaping () -> Void) {
        _answers = answers
        _isTyping = isTyping
        self.onNext = onNext
        _name = State(initialValue: answers.wrappedValue.name)
    }

    private var isEmpty: Bool { name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: "I am Berry. Who are you?", detail: "I make a donut for each of your days.")
                TextField("Your first name", text: $name)
                    .font(Theme.Typeface.lead.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .textContentType(.givenName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($isFocused)
                    .onSubmit(save)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.option)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
                        .strokeBorder(isFocused ? Theme.accent : Theme.hairline, lineWidth: isFocused ? 2 : 1))
                    .onChange(of: name) { _, typed in if typed.count > 30 { name = String(typed.prefix(30)) } }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            Button(isEmpty ? "Skip" : "Next", action: save).buttonStyle(.primary)
        }
        .onChange(of: isFocused) { _, focused in isTyping = focused }
    }

    private func save() {
        answers["name"] = name.trimmingCharacters(in: .whitespaces)
        isFocused = false
        onNext()
    }
}
