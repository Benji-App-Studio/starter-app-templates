import SwiftUI

/// The countdown and the pause button in one: a ring that fills through the hold, with the seconds left
/// in the middle.
struct HoldRing: View {
    let player: ClassPlayer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isHold: Bool { player.part?.kind == .hold }

    private var secondsLabel: String {
        player.secondsLeft == 1 ? "1 second left" : "\(player.secondsLeft) seconds left"
    }

    var body: some View {
        Button { player.togglePause() } label: {
            ZStack {
                Circle().fill(Theme.Player.control)
                Circle()
                    .inset(by: Theme.Size.ringStroke / 2)
                    .stroke(Theme.Player.ink.opacity(0.14), lineWidth: Theme.Size.ringStroke)
                Circle()
                    .inset(by: Theme.Size.ringStroke / 2)
                    .trim(from: 0, to: isHold ? player.ringProgress : 0)
                    .stroke(Theme.Player.accent, style: StrokeStyle(lineWidth: Theme.Size.ringStroke, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(reduceMotion || player.isPaused ? nil : Motion.second, value: player.secondsLeft)
                    // It empties at once for the next hold, it does not run back.
                    .id(player.index)
                    .transition(.opacity.animation(Motion.quick))
                VStack(spacing: 0) {
                    Text("\(player.secondsLeft)")
                        .font(Theme.Typeface.timer)
                        .monospacedDigit()
                        .foregroundStyle(isHold ? Theme.Player.ink : Theme.Player.secondary)
                        .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
                        .animation(Motion.tick, value: player.secondsLeft)
                    Image(systemName: player.isPaused ? "play.fill" : "pause.fill")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(player.isPaused ? Theme.Player.accent : Theme.Player.secondary)
                        .contentTransition(.symbolEffect(.replace))
                }
            }
            .frame(width: Theme.Size.ring, height: Theme.Size.ring)
            .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: player.isPaused)
        .accessibilityLabel(player.isPaused ? "Play" : "Pause")
        .accessibilityValue(secondsLabel)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
