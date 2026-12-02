import SwiftUI

/// The search field, printed as a form line: label, field, ink rule.
struct FoodSearchField: View {
    @Binding var query: String
    var focus: FocusState<LogField?>.Binding
    let onSubmit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text("Food")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.secondary)
                    .accessibilityHidden(true)
                TextField("Search the food list", text: $query)
                    .font(Theme.Typeface.body)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit(onSubmit)
                    .focused(focus, equals: .search)
                if !query.isEmpty {
                    IconButton(title: "Clear search", systemImage: "xmark.circle.fill", font: Theme.Typeface.body, color: Theme.muted) {
                        query = ""
                    }
                }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            LabelRule(weight: Theme.Rule.medium)
        }
    }
}
