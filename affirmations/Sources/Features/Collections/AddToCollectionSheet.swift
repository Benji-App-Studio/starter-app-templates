import SwiftData
import SwiftUI

/// Pick the collections a line belongs to, or make a new one.
struct AddToCollectionSheet: View {
    let item: FeedItem
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \AffirmationCollection.createdAt) private var collections: [AffirmationCollection]
    @State private var createsNew = false
    @State private var showsPaywall = false
    @State private var changes = 0

    var body: some View {
        NavigationStack {
            Group {
                if collections.isEmpty {
                    CollectionsEmptyState(onCreate: startNew)
                } else {
                    ScrollView {
                        VStack(spacing: Theme.Spacing.sm) {
                            ForEach(collections) { collection in
                                CollectionPickRow(collection: collection, isIn: collection.contains(item.id)) {
                                    toggle(collection)
                                }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.md)
                    }
                    .background(Theme.background)
                }
            }
            .navigationTitle("Add to collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(collections.isEmpty ? "Cancel" : "Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Add new", action: startNew)
                }
            }
            .navigationDestination(isPresented: $createsNew) {
                NewCollectionView { collection in
                    add(item, to: collection)
                }
            }
        }
        .tint(Theme.ink)
        .paywallSheet(isPresented: $showsPaywall)
        .sensoryFeedback(.impact(weight: .light), trigger: changes)
    }

    private func startNew() {
        if !model.entitled && collections.count >= PaywallConfig.freeCollections {
            showsPaywall = true
        } else {
            createsNew = true
        }
    }

    private func toggle(_ collection: AffirmationCollection) {
        if let existing = collection.items.first(where: { $0.affirmationID == item.id }) {
            context.delete(existing)
        } else {
            add(item, to: collection)
        }
        changes += 1
    }

    private func add(_ item: FeedItem, to collection: AffirmationCollection) {
        let entry = CollectionItem(affirmationID: item.id, text: item.text)
        context.insert(entry)
        entry.collection = collection
    }
}

private struct CollectionPickRow: View {
    let collection: AffirmationCollection
    let isIn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(collection.name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(collection.countLabel)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SelectionMark(isSelected: isIn)
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: Theme.Size.optionRow)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: collection.items.count)
        .accessibilityAddTraits(isIn ? .isSelected : [])
    }
}
