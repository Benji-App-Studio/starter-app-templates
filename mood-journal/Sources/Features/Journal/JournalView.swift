import SwiftData
import SwiftUI

/// Journal: the four prompt cards, then every mood card and guided entry, newest first, by day.
struct JournalView: View {
    @Environment(\.modelContext) private var context
    @Environment(ToastCenter.self) private var toasts
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \JournalEntry.date, order: .reverse) private var journals: [JournalEntry]
    @State private var sheet: ActivitySheet?
    @State private var deleting: FeedItem?
    @State private var showsStats = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let groups = FeedItem.grouped(checkIns: checkIns, journals: journals)
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    header
                    PromptCards { sheet = $0 }
                    if groups.isEmpty {
                        EmptyStateView(image: "pip-wave", title: "Your journal is waiting",
                                       message: "Track your mood or try a guided prompt. Every entry lands here.")
                    }
                    ForEach(groups, id: \.day) { group in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text(group.day.formatted(.dateTime.day().month(.abbreviated).year()))
                                .font(Theme.Typeface.captionBold)
                                .foregroundStyle(Theme.secondary)
                                .padding(.horizontal, Theme.Spacing.gutter)
                            ForEach(group.items) { item in
                                FeedCard(item: item, edit: { edit(item) }, delete: { deleting = item })
                                    .padding(.horizontal, Theme.Spacing.gutter)
                                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
                            }
                        }
                    }
                }
                .padding(.vertical, Theme.Spacing.md)
            }
            .paperBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showsStats) { StatsView() }
            .animation(Motion.card, value: checkIns.count + journals.count)
        }
        .activitySheet($sheet)
        .confirmationDialog("Are you sure?", isPresented: deleteBinding, titleVisibility: .visible, presenting: deleting) { item in
            Button("Delete", role: .destructive) { delete(item) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("Once deleted, this card cannot be recovered. It will be removed from your stats and journal.")
        }
    }

    private var header: some View {
        HStack {
            Button { showsStats = true } label: {
                Label("Stats", systemImage: "chart.bar.fill")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.plum)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.tapTarget - 6)
                    .background(Theme.plumTint, in: .capsule)
            }
            .buttonStyle(PressStyle())
            Spacer()
            Text("Journal")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Color.clear.frame(width: 80, height: 1)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var deleteBinding: Binding<Bool> {
        Binding { deleting != nil } set: { if !$0 { deleting = nil } }
    }

    private func edit(_ item: FeedItem) {
        switch item {
        case .mood(let checkIn): sheet = .mood(checkIn)
        case .journal(let entry): sheet = .journal(entry.kind, entry)
        }
    }

    private func delete(_ item: FeedItem) {
        switch item {
        case .mood(let checkIn): context.delete(checkIn)
        case .journal(let entry): context.delete(entry)
        }
        toasts.show("Card deleted")
    }
}
