import SwiftUI

/// No food in the list matches the search: say so with the words that were typed, and offer to add
/// it by hand with that name already filled in.
struct NoFoodMatch: View {
    let query: String
    let onManual: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("“\(query)” is not in the food list")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("Add it by hand with the calories from the packet or menu. Grams are optional.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            TextLink(title: "Add “\(query)” by hand", underlined: true, action: onManual)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .bottom) {
            LabelRule(color: Theme.hairline)
        }
    }
}
