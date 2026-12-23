import SwiftData
import SwiftUI

/// FILTER: chips for type, status, account, repeats and categories. Reset clears them all.
struct FilterSheet: View {
    @Binding var filter: EntryFilter
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Account.order) private var accounts: [Account]
    @Query(sort: \Category.order) private var categories: [Category]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    section("Type") {
                        ForEach(EntryKind.allCases) { kind in
                            Chip(title: kind.title, symbol: kind.symbol, isSelected: filter.kinds.contains(kind)) {
                                filter.kinds.formSymmetricDifference([kind])
                            }
                        }
                    }
                    section("Status") {
                        ForEach(EntryFilter.Status.allCases) { status in
                            Chip(title: status.title, isSelected: filter.statuses.contains(status)) {
                                filter.statuses.formSymmetricDifference([status])
                            }
                        }
                    }
                    section("Account") {
                        ForEach(accounts) { account in
                            Chip(title: account.name, isSelected: filter.accounts.contains(account.id)) {
                                filter.accounts.formSymmetricDifference([account.id])
                            }
                        }
                    }
                    section("Repeats") {
                        Chip(title: "Repeating only", symbol: "repeat", isSelected: filter.repeatingOnly) {
                            filter.repeatingOnly.toggle()
                        }
                    }
                    section("Categories") {
                        ForEach(categories) { category in
                            Chip(title: category.name, symbol: category.symbol, isSelected: filter.categories.contains(category.id)) {
                                filter.categories.formSymmetricDifference([category.id])
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .sheetBar("Filter") { dismiss() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Reset") { filter = EntryFilter() }
                        .tint(Theme.accent)
                        .disabled(!filter.isActive)
                }
                .sharedBackgroundVisibility(.hidden)
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            CaptionText(title)
            FlowLayout(spacing: Theme.Spacing.xs) {
                content()
            }
        }
    }
}
