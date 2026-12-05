import SwiftData
import SwiftUI

struct FolderFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let folder: Folder?
    @State private var name = ""
    @State private var emoji = "🎓"
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TextField("Folder name", text: $name)
                        .font(Theme.Typeface.title)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(save)
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    SectionLabel(text: "Icon")
                    EmojiPicker(selection: $emoji)
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle(folder == nil ? "New folder" : "Rename folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(folder == nil ? "Create" : "Save", action: save).disabled(trimmed.isEmpty)
                }
            }
            .onAppear {
                if let folder {
                    name = folder.name
                    emoji = folder.emoji
                }
                focused = true
            }
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        if let folder {
            folder.name = trimmed
            folder.emoji = emoji
        } else {
            context.insert(Folder(name: trimmed, emoji: emoji, sortIndex: context.nextFolderIndex()))
        }
        dismiss()
    }
}
