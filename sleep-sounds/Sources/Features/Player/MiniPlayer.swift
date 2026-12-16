import SwiftUI

/// The pill above the tab bar on every tab: the mix's first icon, its name and count, play/pause.
/// Tapping it opens the mixer. With nothing loaded it points to Sounds.
struct MiniPlayer: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "chevron.up")
                        .font(Theme.Typeface.caption.weight(.bold))
                        .foregroundStyle(Theme.onSky)
                        .accessibilityHidden(true)
                    cover
                    VStack(alignment: .leading, spacing: 0) {
                        Text(mixer.hasSounds ? mixer.title : "Nothing playing")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.onSky)
                            .lineLimit(1)
                        Text(subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.onSky.opacity(0.75))
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint(mixer.hasSounds ? "Opens the mixer" : "Opens Sounds")
            if mixer.hasSounds {
                Button(mixer.isPlaying ? "Pause" : "Play", systemImage: mixer.isPlaying ? "pause.fill" : "play.fill") {
                    mixer.isPlaying ? mixer.pause() : mixer.play()
                }
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onSky)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
                .contentTransition(.symbolEffect(.replace))
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(maxHeight: .infinity)
        // The periwinkle wash marks what is playing on every tab.
        .background(Theme.wash)
        // The system bar above the tabs has a fixed height, so the text stops growing at xLarge
        // and the large content viewer shows it bigger on a long press.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityShowsLargeContentViewer()
        .sensoryFeedback(.impact(weight: .light), trigger: mixer.isPlaying)
    }

    @ViewBuilder private var cover: some View {
        if let first = mixer.sounds.first {
            SoundIcon(sound: SoundLibrary.sound(first.id), size: Theme.Size.miniCover)
        } else {
            Image(systemName: "waveform")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.onSky)
                .frame(width: Theme.Size.miniCover, height: Theme.Size.miniCover)
                .background(Theme.veil, in: .rect(cornerRadius: Theme.Size.miniCover * 0.25))
                .accessibilityHidden(true)
        }
    }

    private var subtitle: String {
        guard mixer.hasSounds else { return "Tap a sound to start" }
        let count = SoundLibrary.count(mixer.sounds)
        if let remaining = mixer.remainingSeconds {
            return "\(count) · \(NightFormat.countdown(remaining))"
        }
        return "\(count) · \(NightFormat.timer(mixer.timerMinutes))"
    }

    private func open() {
        if mixer.hasSounds {
            model.presentsMixer = true
        } else {
            model.tab = .sounds
        }
    }
}
