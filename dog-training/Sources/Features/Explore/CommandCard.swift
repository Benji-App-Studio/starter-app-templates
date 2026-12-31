import SwiftUI

/// A command on the rail and in the grid, with its level, or a seal once it is mastered.
struct CommandCard: View {
    let command: Command
    let isMastered: Bool
    var width: CGFloat? = Theme.Size.tile

    private var level: String { isMastered ? "Mastered" : command.levelTitle }

    var body: some View {
        LibraryTile(id: command.id, pose: command.pose, tint: .of(command), title: command.title, titleLines: 1, width: width) {
            HStack(spacing: Theme.Spacing.xs) {
                if isMastered {
                    Image(systemName: "checkmark.seal.fill")
                } else {
                    LevelBars(level: command.level)
                }
                Text(level)
            }
            .font(Theme.Typeface.small.weight(.medium))
            .foregroundStyle(isMastered ? Theme.mint : Theme.muted)
        }
        .favoriteAction(id: command.id, label: command.title, value: level)
    }
}

/// One, two or three bars for easy, medium and advanced.
struct LevelBars: View {
    let level: Int

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(1...3, id: \.self) { bar in
                Capsule()
                    .fill(bar <= level ? Theme.accent : Theme.track)
                    .frame(width: 4, height: 4 + CGFloat(bar) * 3)
            }
        }
        .accessibilityHidden(true)
    }
}
