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
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SheetHeader(title: folder == nil ? "New folder" : "Rename folder") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if folder == nil {
                        Text("Group decks by subject, course or exam.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        FieldLabel(text: "Folder name")
                        TextField("Folder name", text: $name)
                            .font(Theme.Typeface.body)
                            .focused($focused)
                            .submitLabel(.done)
                            .onSubmit(save)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: 52)
                            .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        FieldLabel(text: "Icon")
                        EmojiPicker(selection: $emoji)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            PrimaryButton(title: folder == nil ? "Create folder" : "Save", isEnabled: !trimmed.isEmpty, action: save)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.surface)
        .presentationCornerRadius(Theme.Radius.tray)
        .onAppear {
            if let folder {
                name = folder.name
                emoji = folder.emoji
            }
            focused = true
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
