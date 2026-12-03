import SwiftUI

/// A sound in the grid: its tile (ringed when it is in the mix), a heart when it is a favourite, a
/// lock when it needs a subscription, and its name. Tap adds or removes it; hold to favourite.
struct SoundTile: View {
    let sound: Sound
    let isInMix: Bool
    let isFavorite: Bool
    let isLocked: Bool
    let onTap: () -> Void
    let onFavorite: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: Theme.Spacing.xs) {
                SoundIcon(sound: sound)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Size.soundTile * 0.25)
                            .strokeBorder(Theme.accent, lineWidth: isInMix ? 3 : 0)
                    }
                    .shadow(color: Theme.accent.opacity(isInMix ? 0.5 : 0), radius: 8)
                    .overlay(alignment: .topTrailing) { badge }
                Text(sound.name)
                    .font(Theme.Typeface.caption.weight(isInMix ? .semibold : .regular))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isInMix)
        .animation(Motion.quick, value: isFavorite)
        .contextMenu {
            Button(isFavorite ? "Remove from favorites" : "Add to favorites", systemImage: isFavorite ? "heart.slash" : "heart", action: onFavorite)
        }
        .accessibilityValue([isInMix ? "In the mix" : nil, isFavorite ? "Favorite" : nil, isLocked ? "Locked" : nil].compactMap(\.self).joined(separator: ", "))
        .accessibilityAddTraits(isInMix ? .isSelected : [])
        .accessibilityAction(named: isFavorite ? "Remove from favorites" : "Add to favorites", onFavorite)
    }

    @ViewBuilder private var badge: some View {
        if isLocked || isFavorite {
            Image(systemName: isLocked ? "lock.fill" : "heart.fill")
                .font(.caption2.weight(.bold))
                .foregroundStyle(isLocked ? Theme.onSky : Theme.danger)
                .frame(width: 22, height: 22)
                .background(isLocked ? Color.black.opacity(0.55) : Theme.surface, in: .circle)
                .offset(x: 6, y: -6)
                .transition(Motion.badgeTransition(reduceMotion: reduceMotion))
                .accessibilityHidden(true)
        }
    }
}
