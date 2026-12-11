import SwiftData
import SwiftUI

/// The person's collections. Free accounts keep one; more need Premium.
struct CollectionsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \AffirmationCollection.createdAt) private var collections: [AffirmationCollection]
    @State private var createsNew = false
    @State private var showsPaywall = false
    @State private var deletions = 0

    var body: some View {
        Group {
            if collections.isEmpty {
                CollectionsEmptyState(onCreate: startNew)
            } else {
                List {
                    ForEach(collections) { collection in
                        NavigationLink {
                            CollectionDetailView(collection: collection)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(collection.name).font(Theme.Typeface.headline)
                                Text(collection.countLabel).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                            }
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets { context.delete(collections[index]) }
                        deletions += 1
                    }
                }
                .profileList()
            }
        }
        .background(Theme.background)
        .navigationTitle("Collections")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New collection", systemImage: "plus", action: startNew)
            }
        }
        .navigationDestination(isPresented: $createsNew) { NewCollectionView() }
        .paywallSheet(isPresented: $showsPaywall)
        .sensoryFeedback(.warning, trigger: deletions)
    }

    private func startNew() {
        if !model.entitled && collections.count >= PaywallConfig.freeCollections {
            showsPaywall = true
        } else {
            createsNew = true
        }
    }
}
