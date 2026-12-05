import SwiftUI

struct NameView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var saved = 0
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text("Your name appears in some affirmations. Leave it empty to read them without it.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            TextField("Your name", text: $name)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit(save)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionRow)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            Spacer()
            PrimaryButton(title: "Save", action: save)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.background)
        .navigationTitle("Name")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            name = model.profile.name
            isFocused = true
        }
        .sensoryFeedback(.success, trigger: saved)
    }

    private func save() {
        model.profile.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        saved += 1
        dismiss()
    }
}
