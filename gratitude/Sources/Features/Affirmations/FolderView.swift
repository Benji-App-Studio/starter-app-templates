import SwiftData
import SwiftUI

/// One "For You" folder: Shuffle Play and Play All, the cards in a grid, and a button to add one.
struct FolderView: View {
    let folder: AffirmationFolder
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var editing: FolderAffirmation?
    @State private var addsNew = false
    @State private var playback: Playback?
    @State private var renames = false
    @State private var newName = ""
    @State private var confirmsDelete = false

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                HStack(spacing: Theme.Spacing.sm) {
                    playButton("Shuffle Play", systemImage: "shuffle") {
                        playback = Playback(items: folder.sortedItems.map(PlayerItem.init).shuffled())
                    }
                    playButton("Play All", systemImage: "play.fill") {
                        playback = Playback(items: folder.sortedItems.map(PlayerItem.init))
                    }
                }
                if folder.items.isEmpty {
                    EmptyState(
                        art: "icon-heart",
                        title: "Make it yours",
                        message: "Add affirmations from the decks, Daily Zen, or write your own.",
                        actionTitle: "Write an affirmation"
                    ) { addsNew = true }
                } else {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                        ForEach(folder.sortedItems) { item in
                            Button { editing = item } label: {
                                AffirmationCardView(text: item.text, background: item.background, foreground: item.foreground,
                                                    photo: item.photo, hasVoice: item.voiceFile != nil)
                            }
                            .buttonStyle(PressStyle(scale: 0.97))
                            .contextMenu {
                                Button("Edit", systemImage: "pencil") { editing = item }
                                Button("Delete", systemImage: "trash", role: .destructive) { delete(item) }
                            }
                            .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                        }
                    }
                    .animation(Motion.list, value: folder.items.count)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Backdrop())
        .navigationTitle(folder.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add affirmation", systemImage: "plus") { addsNew = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Folder", systemImage: "ellipsis") {
                    Button("Rename", systemImage: "pencil") {
                        newName = folder.name
                        renames = true
                    }
                    Button("Delete folder", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
        }
        .sheet(isPresented: $addsNew) {
            AffirmationEditor(folder: folder)
        }
        .sheet(item: $editing) { item in
            AffirmationEditor(folder: folder, affirmation: item)
        }
        .fullScreenCover(item: $playback) { playback in
            AffirmationPlayer(title: folder.name, items: playback.items) { folder.playCount += 1 }
        }
        .alert("Rename folder", isPresented: $renames) {
            TextField("Folder name", text: $newName)
            Button("Save") {
                let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { folder.name = name }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Delete \u{201C}\(folder.name)\u{201D}?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete folder", role: .destructive, action: deleteFolder)
        } message: {
            Text("Its affirmations and recordings are removed from this phone.")
        }
    }

    private func playButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.Typeface.headline)
                .foregroundStyle(folder.items.isEmpty ? Theme.muted : Theme.onAccent)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton - 6)
                .background(folder.items.isEmpty ? Theme.raised : Theme.accent, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .disabled(folder.items.isEmpty)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func delete(_ item: FolderAffirmation) {
        VoiceStore.delete(item.voiceFile)
        context.delete(item)
    }

    private func deleteFolder() {
        for item in folder.items { VoiceStore.delete(item.voiceFile) }
        context.delete(folder)
        dismiss()
    }
}
