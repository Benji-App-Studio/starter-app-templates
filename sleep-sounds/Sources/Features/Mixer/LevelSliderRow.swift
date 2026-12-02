import SwiftUI

/// One sound's level: its hue, its name and the percent, with a slider under them in 5% steps.
/// The slider keeps its own value while it is dragged and follows the mixer when the level is
/// changed elsewhere (the disc), so the two never fight.
struct LevelSliderRow: View {
    let sound: Sound
    let volume: Double
    let onChange: (Double) -> Void

    @State private var level: Double
    @State private var isDragging = false

    init(sound: Sound, volume: Double, onChange: @escaping (Double) -> Void) {
        self.sound = sound
        self.volume = volume
        self.onChange = onChange
        _level = State(initialValue: volume)
    }

    private var percent: Int { Int((level * 100).rounded()) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.sm) {
                Circle()
                    .fill(Color(hex: sound.hue))
                    .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                Text(sound.name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(percent)%")
                    .font(Theme.Typeface.callout)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText(value: Double(percent)))
            }
            .accessibilityHidden(true)

            Slider(value: $level, in: MixSound.minVolume...1, step: LevelAdjustment.stepSize) {
                Text("\(sound.name) level")
            } onEditingChanged: { editing in
                isDragging = editing
            }
            .tint(Color(hex: sound.hue))
            .accessibilityValue("\(percent) percent")
        }
        .onChange(of: level) { _, new in
            if abs(new - volume) > 0.001 { onChange(new) }
        }
        .onChange(of: volume) { _, new in
            if abs(new - level) > 0.001 { level = new }
        }
        // Ticks only for this slider's own drag; a disc drag already ticks on the disc.
        .sensoryFeedback(.selection, trigger: percent) { _, _ in isDragging }
    }
}
