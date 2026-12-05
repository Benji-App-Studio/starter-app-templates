import SwiftUI

/// "What would you like us to call you?" One centred field, up to 24 characters.
struct NameStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var name = ""
    @FocusState private var focused: Bool

    private static let limit = 24
    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        StepScaffold(title: title) {
            TextField("Your name", text: $name)
                .font(Theme.Typeface.title2)
                .multilineTextAlignment(.center)
                .textContentType(.givenName)
                .submitLabel(.continue)
                .focused($focused)
                .onSubmit(leave)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionHeight + Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(focused ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
                }
                .padding(.top, Theme.Spacing.section)
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !trimmed.isEmpty, action: leave)
        }
        .onAppear {
            name = model.answer(Profile.Key.name) ?? ""
            focused = true
        }
        .onChange(of: name) { _, value in
            if value.count > Self.limit { name = String(value.prefix(Self.limit)) }
            model.setAnswer(trimmed.isEmpty ? nil : trimmed, for: Profile.Key.name)
        }
    }

    /// Puts the keyboard away before the next step comes in.
    private func leave() {
        guard !trimmed.isEmpty else { return }
        focused = false
        onNext()
    }
}
