import SwiftUI

/// A command on the rail and in the grid: Biscuit, the title, the level and a tick once mastered.
struct CommandCard: View {
    let command: Command
    let isMastered: Bool
    var width: CGFloat? = Theme.Size.tile

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Mascot(pose: command.pose, size: Theme.Size.smallArt)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.smallArt + Theme.Spacing.md)
                .background(isMastered ? Theme.mintSoft : Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay(alignment: .topTrailing) { FavoriteButton(id: command.id) }
            Text(command.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
            Label(isMastered ? "Mastered" : command.levelTitle, systemImage: isMastered ? "checkmark.seal.fill" : "chart.bar")
                .font(Theme.Typeface.caption)
                .foregroundStyle(isMastered ? Theme.mint : Theme.muted)
        }
        .padding(Theme.Spacing.sm)
        .frame(width: width)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .favoriteAction(id: command.id, label: command.title, value: isMastered ? "Mastered" : command.levelTitle)
    }
}
