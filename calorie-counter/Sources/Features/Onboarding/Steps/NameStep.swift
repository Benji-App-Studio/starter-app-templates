import SwiftUI

struct NameStep: View {
    let context: QuizContext
    @State private var name = ""
    @FocusState private var focused: Bool

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress, anchorsToBottom: true) {
            Text("Welcome")
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
            Art("spot-sunflower", height: 120)
                .frame(maxWidth: .infinity)
            QuizHeading(lead: "Let's get to know each other.", title: "What is your first name?")
            TextField("First name", text: $name)
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.ink)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
                .focused($focused)
                .onSubmit(save)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.option)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.field))
        } bar: {
            BottomActionBar(title: "Next", isEnabled: !trimmed.isEmpty, onBack: context.back, onPrimary: save)
        }
        .onAppear {
            name = context.values.name
            focused = true
        }
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    private func save() {
        guard !trimmed.isEmpty else { return }
        context.answers.wrappedValue["name"] = trimmed
        context.next()
    }
}
