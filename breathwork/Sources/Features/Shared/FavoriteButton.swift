import SwiftUI

/// The heart beside a breath or a set.
struct FavoriteButton: View {
    let id: String
    let name: String
    @Environment(Profile.self) private var profile

    var body: some View {
        let isOn = profile.isFavorite(id)
        Button {
            profile.toggleFavorite(id)
        } label: {
            Image(systemName: isOn ? "heart.fill" : "heart")
                .font(.body.weight(.semibold))
                .foregroundStyle(isOn ? Theme.accent : Theme.secondary)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityLabel("Favorite: \(name)")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
