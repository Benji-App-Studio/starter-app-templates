import SwiftUI

/// Makes a card one VoiceOver element with its own label and offers the heart as a custom action,
/// so the heart's label is not read as part of the card's name.
struct FavoriteAction: ViewModifier {
    let id: String
    let label: String
    let value: String

    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        let isOn = model.favorites.contains(id)
        return content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isOn ? "\(label), favorite" : label)
            .accessibilityValue(value)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(named: isOn ? "Remove from favorites" : "Add to favorites") {
                model.toggleFavorite(id)
            }
    }
}

extension View {
    func favoriteAction(id: String, label: String, value: String) -> some View {
        modifier(FavoriteAction(id: id, label: label, value: value))
    }
}
