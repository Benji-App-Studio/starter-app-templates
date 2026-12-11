import SwiftData
import SwiftUI

/// The second tab: "For You" folders of the person's own affirmations, then the bundled decks by section.
/// Premium decks show a padlock and open the paywall sheet on the free plan.
struct AffirmationsView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Query(sort: \AffirmationFolder.createdAt) private var folders: [AffirmationFolder]
    @State private var path = NavigationPath()
    @State private var namesFolder = false
    @State private var folderName = ""

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "For You")
                            .padding(.horizontal, Theme.Spacing.gutter)
                        ScrollView(.horizontal) {
                            HStack(spacing: Theme.Spacing.sm) {
                                NewFolderTile { namesFolder = true }
                                ForEach(folders) { folder in
                                    NavigationLink(value: folder) {
                                        FolderTile(folder: folder)
                                    }
                                    .buttonStyle(PressStyle(scale: 0.97))
                                }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .animation(Motion.list, value: folders.count)
                        }
                        .scrollIndicators(.hidden)
                    }
                    ForEach(AffirmationLibrary.sections, id: \.self) { section in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: section)
                                .padding(.horizontal, Theme.Spacing.gutter)
                            ScrollView(.horizontal) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(AffirmationLibrary.decks.filter { $0.section == section }) { deck in
                                        Button { open(deck) } label: {
                                            DeckCard(deck: deck, isLocked: !deck.isFree && !model.isPremium)
                                        }
                                        .buttonStyle(PressStyle(scale: 0.97))
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.gutter)
                            }
                            .scrollIndicators(.hidden)
                        }
                    }
                }
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Backdrop())
            .tabHeader("Affirmations")
            .navigationDestination(for: AffirmationFolder.self) { folder in
                FolderView(folder: folder)
            }
            .navigationDestination(for: AffirmationDeck.self) { deck in
                DeckView(deck: deck)
            }
            .alert("New folder", isPresented: $namesFolder) {
                TextField("Folder name", text: $folderName)
                Button("Create") { createFolder() }
                Button("Cancel", role: .cancel) { folderName = "" }
            } message: {
                Text("Collect the affirmations that speak to you.")
            }
        }
    }

    private func open(_ deck: AffirmationDeck) {
        if deck.isFree || model.isPremium {
            path.append(deck)
        } else {
            router.showsPaywall = true
        }
    }

    private func createFolder() {
        let name = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
        folderName = ""
        guard !name.isEmpty else { return }
        let folder = AffirmationFolder(name: name, tint: folders.count % Theme.Pastel.all.count)
        context.insert(folder)
        path.append(folder)
    }
}
