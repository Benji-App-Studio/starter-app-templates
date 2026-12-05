import SwiftData
import SwiftUI

/// Affirmations in the person's own words. They join the General feed and have their own topic.
struct OwnAffirmationsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \OwnAffirmation.createdAt, order: .reverse) private var own: [OwnAffirmation]
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @State private var writesNew = false
    @State private var editing: OwnAffirmation?
    @State private var showsPaywall = false
    @State private var deletions = 0

    private var favoriteIDs: Set<String> { Set(favorites.map(\.affirmationID)) }

    var body: some View {
        Group {
            if own.isEmpty {
                VStack(spacing: Theme.Spacing.lg) {
                    Spacer()
                    Image("art-pen")
                        .resizable()
                        .scaledToFit()
                        .frame(height: Theme.Size.spotArt)
                        .accessibilityHidden(true)
                    StepHeading(title: "Say it your way", subtitle: "Write an affirmation in your own words. It joins your General feed and gets a topic of its own.")
                    Spacer()
                    PrimaryButton(title: "Write an affirmation", action: startNew)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            } else {
                List {
                    ForEach(own) { line in
                        LineRow(text: line.text, isFavorite: favoriteIDs.contains(line.affirmationID)) {
                            FavoriteActions.toggle(id: line.affirmationID, text: line.text, favorites: favorites, in: context)
                        }
                        .contentShape(.rect)
                        .onTapGesture { editing = line }
                        .accessibilityAddTraits(.isButton)
                        .accessibilityHint("Edits this affirmation")
                    }
                    .onDelete { offsets in
                        for index in offsets { context.delete(own[index]) }
                        deletions += 1
                    }
                }
                .profileList()
            }
        }
        .background(Theme.background)
        .navigationTitle("Your own")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New affirmation", systemImage: "plus", action: startNew)
            }
        }
        .sheet(isPresented: $writesNew) { OwnEditorSheet(existing: nil) }
        .sheet(item: $editing) { OwnEditorSheet(existing: $0) }
        .paywallSheet(isPresented: $showsPaywall)
        .sensoryFeedback(.warning, trigger: deletions)
    }

    private func startNew() {
        if !model.entitled && own.count >= PaywallConfig.freeOwnAffirmations {
            showsPaywall = true
        } else {
            writesNew = true
        }
    }
}
