import SwiftUI

/// A curated mix as a square of painted art with its title over a soft shade: Home and Sleep carousels.
struct MixCover: View {
    let mix: CuratedMix
    var size: CGFloat = Theme.Size.coverCard
    var isLocked = false
    var isCurrent = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(decorative: mix.cover)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .overlay(alignment: .topTrailing) {
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.onSky)
                            .padding(Theme.Spacing.xs)
                            .background(.black.opacity(0.45), in: .circle)
                            .padding(Theme.Spacing.xs)
                    }
                }
                .overlay {
                    if isCurrent {
                        RoundedRectangle(cornerRadius: Theme.Radius.card)
                            .strokeBorder(Theme.accent, lineWidth: 3)
                    }
                }
            Text(mix.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Text("Mix · \(SoundLibrary.count(mix.sounds))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
        }
        .frame(width: size, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Locked" : (isCurrent ? "Playing" : ""))
    }
}
