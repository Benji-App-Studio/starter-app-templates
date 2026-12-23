import SwiftData
import SwiftUI

/// "Add to folder": every folder, plus making a new one. Used by deck lines and Daily Zen cards.
struct AddToFolderMenu: View {
    let text: String
    var compact = true
    let added: (String) -> Void
    @Environment(\.modelContext) private var context
    @Query(sort: \AffirmationFolder.createdAt) private var folders: [AffirmationFolder]
    @State private var namesFolder = false
    @State private var folderName = ""
    @State private var addedCount = 0

    var body: some View {
        Menu {
            Section("Add to folder") {
                ForEach(folders) { folder in
                    Button(folder.name, systemImage: "folder") { add(to: folder) }
                }
                Button("New folder…", systemImage: "folder.badge.plus") { namesFolder = true }
            }
        } label: {
            if compact {
                Image(systemName: "plus.circle")
                    .font(.title3)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            } else {
                Label("Add to folder", systemImage: "folder.badge.plus")
            }
        }
        .accessibilityLabel("Add to folder")
        .sensoryFeedback(.success, trigger: addedCount)
        .alert("New folder", isPresented: $namesFolder) {
            TextField("Folder name", text: $folderName)
            Button("Create and add") { createAndAdd() }
            Button("Cancel", role: .cancel) { folderName = "" }
        }
    }

    private func add(to folder: AffirmationFolder) {
        let colour = Theme.Card.all[folder.items.count % Theme.Card.all.count]
        let item = FolderAffirmation(text: text, background: Int(colour))
        folder.items.append(item)
        addedCount += 1
        added(folder.name)
    }

    private func createAndAdd() {
        let name = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
        folderName = ""
        guard !name.isEmpty else { return }
        let folder = AffirmationFolder(name: name, tint: folders.count % Theme.Pastel.all.count)
        context.insert(folder)
        add(to: folder)
    }
}
