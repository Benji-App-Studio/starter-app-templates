import SwiftUI

/// A code from the maker of the app. It opens the lower price for 12 months.
struct CodeView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @State private var code = ""
    @State private var isWrong = false
    @FocusState private var isTyping: Bool

    private var clean: String { code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }

    var body: some View {
        SheetPage(title: "I have a code") {
            Card(padding: Theme.Spacing.md) {
                TextField("Code", text: $code)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($isTyping)
                    .onSubmit(use)
                    .frame(minHeight: Theme.Size.row)
            }
            if isWrong { ProblemText("This code is not known. Check the letters.") }
        } foot: {
            MainButton(title: "Use the code", action: use).disabled(clean.isEmpty).opacity(clean.isEmpty ? 0.5 : 1)
        }
        .presentationDetents([.medium, .large])
        .onAppear { isTyping = true }
        .onChange(of: code) { isWrong = false }
        .sensoryFeedback(.error, trigger: isWrong) { _, new in new }
    }

    private func use() {
        guard !clean.isEmpty else { return }
        guard PaywallConfig.codes.contains(clean) else { return isWrong = true }
        model.redeemedCode = clean
        isTyping = false
        navigator.askPrice(.general)
    }
}
