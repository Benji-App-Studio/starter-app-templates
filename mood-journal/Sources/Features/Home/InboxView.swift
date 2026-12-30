import SwiftData
import SwiftUI

/// Notifications: what the app has told you, newest first. Swipe to clear one.
struct InboxView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Query(sort: \InboxItem.date, order: .reverse) private var items: [InboxItem]

    var body: some View {
        List {
            if items.isEmpty {
                EmptyStateView(image: "pip-rest", title: "There is nothing here yet",
                               message: "All your notifications will appear here")
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            ForEach(items) { item in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: item.symbol)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                        .background(Theme.accent.opacity(0.12), in: .circle)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(item.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(item.body)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        Text(item.date, format: .relative(presentation: .named))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .padding(.vertical, Theme.Spacing.xxs)
                .listRowBackground(Theme.card)
                .accessibilityElement(children: .combine)
            }
            .onDelete { offsets in
                offsets.map { items[$0] }.forEach(context.delete)
                try? context.save()
            }
        }
        .onAppear { model.inboxSeenAt = .now }
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}
