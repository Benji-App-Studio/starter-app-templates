import SwiftData
import SwiftUI

/// Which entries the list shows. Nothing chosen means all of them.
struct FilterSheet: View {
    @Binding var filter: EntryFilter
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Account.order) private var accounts: [Account]
    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    section("Kind") {
                        ForEach(EntryKind.allCases) { kind in
                            Chip(title: kind.title, isSelected: filter.kinds.contains(kind)) { filter.kinds.formSymmetricDifference([kind]) }
                        }
                        ForEach(EntryFilter.Status.allCases) { status in
                            Chip(title: status.title, isSelected: filter.statuses.contains(status)) { filter.statuses.formSymmetricDifference([status]) }
                        }
                        Chip(title: "Repeats", symbol: "repeat", isSelected: filter.repeatingOnly) { filter.repeatingOnly.toggle() }
                    }
                    section("Account") {
                        ForEach(accounts) { account in
                            Chip(title: account.name, isSelected: filter.accounts.contains(account.id)) { filter.accounts.formSymmetricDifference([account.id]) }
                        }
                    }
                    section("Category") {
                        ForEach(categories) { category in
                            Chip(title: category.name, symbol: category.symbol, isSelected: filter.categories.contains(category.id)) {
                                filter.categories.formSymmetricDifference([category.id])
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .sheetBar("Filter") { dismiss() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Clear") { filter = EntryFilter() }
                        .tint(Theme.accentInk)
                        .disabled(!filter.isActive)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            GroupTitle(title)
            FlowLayout(spacing: Theme.Spacing.xs) { content() }
        }
    }
}
