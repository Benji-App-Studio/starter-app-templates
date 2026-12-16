import SwiftUI

/// A command on the rail and in the grid: a full-colour tile with Biscuit on top and the title and
/// level in white below (a seal once mastered).
struct CommandCard: View {
    let command: Command
    let isMastered: Bool
    var width: CGFloat? = Theme.Size.tile

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Mascot(pose: command.pose, size: Theme.Size.tileArt)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.tileArt)
                // Starts below the heart and crown discs, so the corners never sit on Biscuit.
                .padding(.top, Theme.Size.heartDisc + Theme.Spacing.xs)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(command.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Label(isMastered ? "Mastered" : command.levelTitle, systemImage: isMastered ? "checkmark.seal.fill" : "chart.bar.fill")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.sm)
            .padding(.top, Theme.Spacing.xs)
        }
        .frame(width: width)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .background(TilePalette.color(at: Library.commands.firstIndex { $0.id == command.id } ?? 0), in: .rect(cornerRadius: Theme.Radius.row))
        .overlay(alignment: .topTrailing) {
            FavoriteButton(id: command.id, onTile: true)
                .padding(Theme.Spacing.xxs)
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        // Fixed-width tiles: text stops growing at the largest non-accessibility size so titles fit.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .favoriteAction(id: command.id, label: command.title, value: isMastered ? "Mastered" : command.levelTitle)
    }
}
