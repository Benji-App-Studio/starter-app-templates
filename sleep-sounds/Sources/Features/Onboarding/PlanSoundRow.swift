import SwiftUI

/// One sound in the plan: its hue, its name, a level bar and the level in percent.
struct PlanSoundRow: View {
    let entry: MixSound
    let isRevealed: Bool

    private var sound: Sound { SoundLibrary.sound(entry.id) }
    private var percent: Int { isRevealed ? Int((entry.volume * 100).rounded()) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                Circle()
                    .fill(Color(hex: sound.hue))
                    .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                Text(sound.name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(percent)%")
                    .font(Theme.Typeface.callout)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText(value: Double(percent)))
            }
            Capsule()
                .fill(Theme.hairline)
                .frame(height: Theme.Size.arcWidth)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Color(hex: sound.hue))
                        .scaleEffect(x: isRevealed ? entry.volume : 0.001, anchor: .leading)
                }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sound.name)
        .accessibilityValue("\(Int((entry.volume * 100).rounded())) percent")
    }
}
