import SwiftUI

struct SortSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var sort: CardSort

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            SheetHeader(title: "Sort cards") { dismiss() }
                .padding(.bottom, Theme.Spacing.xxs)
            ScrollView {
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(CardSort.allCases) { option in
                        SheetRow(title: option.title, isSelected: option == sort) {
                            sort = option
                            dismiss()
                        }
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .presentationDetents([.height(420), .large])
        .presentationCornerRadius(Theme.Radius.tray)
        .presentationBackground(Theme.surface)
    }
}
