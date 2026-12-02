import SwiftUI

/// One sound: a soft disc filled at low opacity with its hue when it is in the mix, with a
/// three-quarter level arc around it. Tap adds or removes it; hold for a moment, then drag up or
/// down to set the level, with a tick every five percent. A quick swipe still scrolls the page.
struct SoundDisc: View {
    let sound: Sound
    /// The level when the sound is in the mix; nil when it is not.
    let volume: Double?
    let onToggle: () -> Void
    let onVolume: (Double) -> Void

    @GestureState private var adjustment: LevelAdjustment?

    /// The arc covers three quarters of the circle, open at the bottom.
    private static let sweep = 0.75
    private static let holdDuration = 0.18

    private var isActive: Bool { volume != nil }
    private var shownLevel: Double { adjustment?.level ?? volume ?? 0 }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Circle()
                    .fill(isActive ? Color(hex: sound.hue).opacity(Theme.Tint.disc) : Theme.veil)
                    .padding(Theme.Spacing.xs)
                Circle()
                    .trim(from: 0, to: Self.sweep)
                    .stroke(Theme.hairline, style: StrokeStyle(lineWidth: Theme.Size.arcWidth, lineCap: .round))
                    .rotationEffect(.degrees(135))
                    .opacity(isActive ? 1 : 0)
                Circle()
                    .trim(from: 0, to: Self.sweep * shownLevel)
                    .stroke(Theme.ink, style: StrokeStyle(lineWidth: Theme.Size.arcWidth, lineCap: .round))
                    .rotationEffect(.degrees(135))
                Image(systemName: sound.symbol)
                    .font(.title3)
                    .foregroundStyle(isActive ? Theme.ink : Theme.muted)
            }
            .frame(width: Theme.Size.soundDisc, height: Theme.Size.soundDisc)
            .scaleEffect(adjustment == nil ? 1 : 1.06)

            Text(adjustment.map { "\($0.step * 5)%" } ?? sound.name)
                .font(Theme.Typeface.caption)
                .monospacedDigit()
                .foregroundStyle(isActive ? Theme.ink : Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
        .contentShape(.rect)
        .gesture(adjust.exclusively(before: TapGesture().onEnded(onToggle)))
        .animation(Motion.level, value: volume)
        .animation(Motion.quick, value: adjustment == nil)
        .onChange(of: adjustment?.step) { old, step in
            // Commit only real steps: a hold without a drag leaves the level as it was.
            if let step, old != nil { onVolume(Double(step) / 20) }
        }
        .sensoryFeedback(.selection, trigger: adjustment?.step) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: isActive)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sound.name)
        .accessibilityValue(volume.map { "\(Int(($0 * 100).rounded())) percent" } ?? "Not in the mix")
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
        .accessibilityHint(isActive ? "Swipe up or down to change the level" : "Adds it to the mix")
        .accessibilityAction(.default, onToggle)
        .accessibilityAdjustableAction(adjustForAccessibility)
    }

    /// Hold, then drag. A hold on a sound that is not in the mix adds it when the finger lifts.
    private var adjust: some Gesture {
        LongPressGesture(minimumDuration: Self.holdDuration)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .updating($adjustment) { value, state, _ in
                guard case .second(true, let drag) = value, let volume else { return }
                let start = state?.start ?? volume
                let travel = (drag?.translation.height ?? 0) / Theme.Proportion.volumeDragRange
                state = LevelAdjustment(start: start, level: min(1, max(MixSound.minVolume, start - travel)))
            }
            .onEnded { _ in
                if !isActive { onToggle() }
            }
    }

    private func adjustForAccessibility(_ direction: AccessibilityAdjustmentDirection) {
        guard let volume else {
            if direction == .increment { onToggle() }
            return
        }
        switch direction {
        case .increment: onVolume(min(1, volume + 0.05))
        case .decrement: onVolume(max(MixSound.minVolume, volume - 0.05))
        @unknown default: break
        }
    }
}
