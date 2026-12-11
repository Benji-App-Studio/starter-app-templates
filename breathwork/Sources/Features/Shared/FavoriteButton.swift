import SwiftUI

/// A heart that saves an exercise or routine to Favorites.
struct FavoriteButton: View {
    let id: String
    var tint: Color = .white
    @Environment(Profile.self) private var profile

    var body: some View {
        let on = profile.isFavorite(id)
        Button {
            withAnimation(Motion.quick) { profile.toggleFavorite(id) }
        } label: {
            Image(systemName: on ? "heart.fill" : "heart")
                .font(.body.weight(.semibold))
                .foregroundStyle(on ? Theme.Dusk.coral : tint)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(on ? "Remove from favorites" : "Add to favorites")
        .sensoryFeedback(.selection, trigger: on)
    }
}
