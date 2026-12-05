import SwiftUI

struct SortSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var sort: CardSort

    var body: some View {
        NavigationStack {
            List(CardSort.allCases) { option in
                Button {
                    sort = option
                    dismiss()
                } label: {
                    HStack {
                        Text(option.title).foregroundStyle(Theme.ink)
                        Spacer()
                        if option == sort {
                            Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(Theme.accent)
                        }
                    }
                    .frame(minHeight: Theme.Size.tap)
                }
                .accessibilityAddTraits(option == sort ? .isSelected : [])
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Sort cards")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }
}
