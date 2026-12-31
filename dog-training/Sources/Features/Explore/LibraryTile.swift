import SwiftUI

/// A course or a command on the rails and in the grids: Biscuit in his window, and the words on the card
/// under it. The heart and the crown have the window's corners, above his head.
struct LibraryTile<Foot: View>: View {
    let id: String
    let pose: MascotPose
    let tint: TileTint
    let title: String
    var titleLines = 2
    var isLocked = false
    var width: CGFloat? = Theme.Size.tile
    @ViewBuilder let foot: Foot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtWindow(pose: pose, tint: tint, size: Theme.Size.tileArt, floor: 0.86)
                .frame(height: Theme.Size.tileWindow)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(titleLines, reservesSpace: true)
                    .minimumScaleFactor(titleLines == 1 ? 0.85 : 1)
                    .multilineTextAlignment(.leading)
                foot
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: width)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .overlay(alignment: .topTrailing) {
            FavoriteButton(id: id, onTile: true)
                .padding(Theme.Spacing.xxs)
        }
        .overlay(alignment: .topLeading) {
            if isLocked { ProCrown().padding(Theme.Spacing.sm) }
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        // Fixed-width tiles: text stops growing at the largest non-accessibility size so titles fit.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }
}
