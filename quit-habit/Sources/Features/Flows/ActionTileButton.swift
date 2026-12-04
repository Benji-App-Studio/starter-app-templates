import SwiftUI

struct ActionTileButton: View {
    let tile: ActionTile
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Image(systemName: tile.symbol)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(tile.tint)
                Text(tile.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Theme.Size.exploreArt)
            .card(fill: tile.tint.opacity(0.12))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
