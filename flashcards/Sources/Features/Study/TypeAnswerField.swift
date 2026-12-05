import SwiftUI

/// Type-the-answer mode: check what you typed against the back of the card.
struct TypeAnswerField: View {
    @Binding var text: String
    let answer: String
    let revealed: Bool
    let onCheck: () -> Void
    @FocusState private var focused: Bool

    private var isCorrect: Bool {
        normalize(text) == normalize(answer)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                TextField("Type the answer", text: $text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit(onCheck)
                    .disabled(revealed)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 48)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(borderColor, lineWidth: revealed ? 2 : 1)
                    }
                if !revealed {
                    Button { onCheck() } label: {
                        Text("Check")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: 48)
                            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                            .contentShape(.rect)
                    }
                        .buttonStyle(PressStyle())
                }
            }
            if revealed {
                Label(isCorrect ? "Correct" : "Not quite. The answer is shown above.",
                      systemImage: isCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(isCorrect ? Theme.success : Theme.warning)
            }
        }
        .onAppear { focused = true }
    }

    private var borderColor: Color {
        guard revealed else { return Theme.hairline }
        return isCorrect ? Theme.success : Theme.warning
    }

    private func normalize(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    }
}
