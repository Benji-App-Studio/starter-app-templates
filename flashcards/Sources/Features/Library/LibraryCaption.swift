import SwiftUI

/// Under a library box: already yours, for Premium, or free to add.
struct LibraryCaption: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppModel.self) private var model
    let deck: StarterDeck
    let isAdded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Text(deck.title).foregroundStyle(Theme.ink)
            }
            if isAdded {
                Label("In your boxes", systemImage: "checkmark").foregroundStyle(Theme.success)
            } else if model.isLocked(deck) {
                Label("Premium", systemImage: "lock.fill").foregroundStyle(Theme.accent)
            } else {
                Text("\(deck.cards.count) cards").foregroundStyle(Theme.secondary)
            }
        }
        .labelIconToTitleSpacing(4)
        .font(Theme.Typeface.caption.weight(.semibold))
        // As wide as its box: larger words would break in two.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHidden(true)
    }
}
