import SwiftUI

/// The heart on cards and detail screens.
struct FavoriteButton: View {
    let id: String

    @Environment(AppModel.self) private var model

    private var isOn: Bool { model.favorites.contains(id) }

    var body: some View {
        Button { model.toggleFavorite(id) } label: {
            Image(systemName: isOn ? "heart.fill" : "heart")
                .font(.body.weight(.semibold))
                .foregroundStyle(isOn ? Theme.accent : Theme.muted)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityLabel(isOn ? "Remove from favorites" : "Add to favorites")
    }
}
