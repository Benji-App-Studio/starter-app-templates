import SwiftData
import SwiftUI

/// Write or edit an affirmation in your own words.
struct OwnEditorSheet: View {
    /// nil to write a new one.
    let existing: OwnAffirmation?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var saved = 0
    @FocusState private var isFocused: Bool

    private let limit = 140
    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
                TextField("I am…", text: $text, axis: .vertical)
                    .font(Theme.Typeface.title3.weight(.regular))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(4...7)
                    .focused($isFocused)
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                Text("\(text.count)/\(limit)")
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: text.count)
                Spacer()
                PrimaryButton(title: "Save", isEnabled: !trimmed.isEmpty, action: save)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.background)
            .navigationTitle(existing == nil ? "New affirmation" : "Edit affirmation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .tint(Theme.ink)
        .onAppear {
            text = existing?.text ?? ""
            isFocused = true
        }
        .onChange(of: text) { _, new in
            if new.count > limit { text = String(new.prefix(limit)) }
        }
        .sensoryFeedback(.success, trigger: saved)
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        if let existing {
            existing.text = trimmed
        } else {
            context.insert(OwnAffirmation(text: trimmed))
        }
        saved += 1
        dismiss()
    }
}
