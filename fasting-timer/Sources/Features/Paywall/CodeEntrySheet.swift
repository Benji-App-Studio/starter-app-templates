import SwiftUI

/// The code field. A code that isn't known says so under the field.
struct CodeEntrySheet: View {
    let onAccept: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var code = ""
    @State private var problem: String?
    @State private var attempts = 0
    @FocusState private var focused: Bool

    private var trimmed: String { code.trimmingCharacters(in: .whitespaces).uppercased() }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                TextField("Invite code", text: $code)
                    .font(Theme.Typeface.title2)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($focused)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.optionHeight)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.row)
                            .strokeBorder(problem == nil ? (focused ? Theme.accent : Theme.hairline) : Theme.danger, lineWidth: Theme.Stroke.selected)
                    }
                    .onSubmit(apply)
                if let problem {
                    Text(problem)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.danger)
                        .transition(.opacity)
                }
                Spacer()
                PrimaryButton(title: "Apply code", isEnabled: !trimmed.isEmpty, action: apply)
            }
            .padding(Theme.Spacing.gutter)
            .background(Theme.background)
            .navigationTitle("Enter your code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark", role: .cancel) { dismiss() }
                }
            }
            .animation(Motion.quick, value: problem)
        }
        .presentationDetents([.medium])
        .sensoryFeedback(.error, trigger: attempts)
        .onAppear { focused = true }
        .onChange(of: code) { problem = nil }
    }

    private func apply() {
        guard !trimmed.isEmpty else { return }
        if PaywallConfig.inviteCodes.contains(trimmed) {
            onAccept(trimmed)
        } else {
            problem = "That code isn't valid. Check the spelling and try again."
            attempts += 1
        }
    }
}
