import SwiftUI

/// A mix as a row: its art (a painted cover or the first sound's icon), name, count and timer.
struct MixRow: View {
    let title: String
    let sounds: [MixSound]
    let timerMinutes: Int?
    var cover: String?
    var isLocked = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                art
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text("Mix · \(SoundLibrary.count(sounds)) · \(NightFormat.timer(timerMinutes))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isLocked ? "lock.fill" : "play.circle.fill")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(isLocked ? Theme.muted : Theme.accent)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityValue(isLocked ? "Locked" : "")
        .accessibilityHint("Plays this mix")
    }

    @ViewBuilder private var art: some View {
        if let cover {
            Image(decorative: cover)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.mixerTile, height: Theme.Size.mixerTile)
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .accessibilityHidden(true)
        } else if let first = sounds.first {
            SoundIcon(sound: SoundLibrary.sound(first.id), size: Theme.Size.mixerTile)
        }
    }
}
