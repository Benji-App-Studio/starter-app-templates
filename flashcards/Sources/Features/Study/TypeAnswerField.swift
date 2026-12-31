import SwiftUI

/// The answer field under the card. The keyboard's Done and the button beside it turn the card. The
/// keyboard stays up from card to card while there is something to type.
struct TypeAnswerField: View {
    @Binding var text: String
    /// False while the card asks for no words: the field waits without its keyboard.
    let wantsKeyboard: Bool
    let onCheck: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField("Type the answer", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.done)
                .onSubmit {
                    focused = true
                    onCheck()
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.primaryButton)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            Button(action: onCheck) {
                Text("Check")
                    .lineLimit(1)
                    .fixedSize()
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onPaper)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .frame(minHeight: Theme.Size.primaryButton)
                    .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        // One line with a button beside it: larger words would break in two.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .task(id: wantsKeyboard) {
            // The study screen and its cards arrive first, and lie still before the page grows again.
            try? await Task.sleep(for: wantsKeyboard ? Motion.beforeKeyboard : Motion.beforeKeyboardLeaves)
            guard !Task.isCancelled else { return }
            focused = wantsKeyboard
        }
    }

    /// Case, accents and punctuation do not matter. "Türkiye (Turkey)" is right with either name or both.
    static func matches(_ typed: String, _ answer: String) -> Bool {
        let given = normalized(typed)
        var right = [answer]
        // Brackets in a formula are part of the answer.
        if !answer.contains("="), let names = answer.wholeMatch(of: /(.+) \(([^()]+)\)/) {
            right += [String(names.output.1), String(names.output.2)]
        }
        return !given.isEmpty && right.contains { normalized($0) == given }
    }

    private static func normalized(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
