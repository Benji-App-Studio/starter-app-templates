import SwiftUI

/// "What is your name?": Berry's sunflower on top, one prompt, and a labelled field with a clear button.
struct NameStep: View {
    let context: QuizContext
    @State private var name = ""
    @FocusState private var focused: Bool

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress, anchorsToBottom: true) {
            Art("spot-sunflower", height: 110)
                .frame(maxWidth: .infinity)
            Text("Welcome")
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
            Text("Let's get to know each other 😊\nWhat is your name?")
                .font(Theme.Typeface.question)
                .foregroundStyle(Theme.body)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            field
        } bar: {
            BottomActionBar(title: "Next", isEnabled: !trimmed.isEmpty, onBack: context.back, onPrimary: save, docked: focused)
        }
        .onAppear {
            name = context.values.name
            focused = true
        }
    }

    /// A small floating label over the value, and a clear button once something is typed.
    private var field: some View {
        HStack(spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: 2) {
                Text("First name")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
                TextField("First name", text: $name, prompt: Text(""))
                    .font(Theme.Typeface.lead)
                    .foregroundStyle(Theme.ink)
                    .textContentType(.givenName)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.next)
                    .focused($focused)
                    .onSubmit(save)
            }
            if !name.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") { name = "" }
                    .labelStyle(.iconOnly)
                    .font(.body)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
                    .transition(.opacity)
            }
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xxs)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.option)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.quick, value: name.isEmpty)
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    private func save() {
        guard !trimmed.isEmpty else { return }
        context.answers.wrappedValue["name"] = trimmed
        context.next()
    }
}
