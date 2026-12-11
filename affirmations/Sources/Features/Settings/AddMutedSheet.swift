import SwiftUI

struct AddMutedSheet: View {
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var word = ""
    @State private var saved = 0
    @FocusState private var isFocused: Bool

    private var trimmed: String { word.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var isDuplicate: Bool {
        settings.state.mutedWords.contains { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("You will no longer see lines with this word in your feed, practice or reminders.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                TextField("A word or phrase", text: $word)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .autocorrectionDisabled()
                    .focused($isFocused)
                    .submitLabel(.done)
                    .onSubmit(save)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.optionRow)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                if isDuplicate {
                    Label("That one is already muted", systemImage: "info.circle")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .transition(.opacity)
                }
                Spacer()
                PrimaryButton(title: "Save", isEnabled: !trimmed.isEmpty && !isDuplicate, action: save)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.background)
            .navigationTitle("Add muted content")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .animation(Motion.quick, value: isDuplicate)
        }
        .tint(Theme.ink)
        .onAppear { isFocused = true }
        .sensoryFeedback(.success, trigger: saved)
    }

    private func save() {
        guard !trimmed.isEmpty, !isDuplicate else { return }
        settings.state.mutedWords.append(trimmed)
        saved += 1
        dismiss()
    }
}
