import SwiftUI

/// The one coach mark: the feed dims and a note points at the heart. A tap anywhere closes it.
struct CoachOverlay: View {
    let onClose: () -> Void
    /// The spotlit heart: favorites the card underneath and closes the note.
    let onHeart: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.5)
                .onTapGesture(perform: onClose)
            VStack(spacing: 0) {
                Text("Favorite \(FavoriteGoalChip.goal) affirmations to shape your feed")
                    .font(Theme.Typeface.subheadline.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(Theme.Spacing.sm)
                    .frame(width: 200)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.surface)
                    .offset(y: -3)
                Button("Add to favorites", systemImage: "heart", action: onHeart)
                    .labelStyle(.iconOnly)
                    .font(.system(size: FeedLayout.actionIcon))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(.white.opacity(0.22), in: .rect(cornerRadius: Theme.Radius.control))
                    .padding(.top, Theme.Spacing.xxs)
            }
            // The heart sits half an action gap right of centre, a little above the hint line.
            .offset(x: (FeedLayout.actionGap + Theme.Size.tapTarget) / 2)
            .padding(.bottom, FeedLayout.actionsBottom + 26)
        }
        .ignoresSafeArea()
        .accessibilityAddTraits(.isModal)
    }
}
