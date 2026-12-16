import SwiftUI

/// The heart on cards and detail screens.
struct FavoriteButton: View {
    let id: String
    /// On colour tiles the heart is white on a dark translucent disc, so it reads on any colour.
    var onTile = false

    @Environment(AppModel.self) private var model

    private var isOn: Bool { model.favorites.contains(id) }

    var body: some View {
        Button { model.toggleFavorite(id) } label: {
            Image(systemName: isOn ? "heart.fill" : "heart")
                .font(onTile ? .subheadline.weight(.bold) : .body.weight(.semibold))
                .foregroundStyle(onTile ? .white : (isOn ? Theme.accent : Theme.muted))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: onTile ? Theme.Size.heartDisc : nil, height: onTile ? Theme.Size.heartDisc : nil)
                .background(onTile ? Color.black.opacity(0.22) : .clear, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityLabel(isOn ? "Remove from favorites" : "Add to favorites")
    }
}
