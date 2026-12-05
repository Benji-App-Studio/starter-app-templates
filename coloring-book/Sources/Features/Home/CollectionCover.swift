import SwiftUI

/// A collection as a painted cover with its name under it.
struct CollectionCover: View {
    let category: PageCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Image(decorative: category.coverName)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline) }
                Text(category.title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(category.title) collection")
    }
}
