import SwiftUI

/// The figure in the middle of the mesh: the countdown while the mix plays, otherwise the timer it
/// will play with, and tonight's band under it with the clock times. Tapping it opens the timer dial.
struct TimerReadout: View {
    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var numeralSize = Theme.Size.numeral
    let onTap: () -> Void

    private enum Mode: Hashable {
        case countdown, allNight, held, setting
    }

    private var mode: Mode {
        if mixer.isHeld { return .held }
        guard mixer.isPlaying else { return .setting }
        return mixer.remainingSeconds == nil ? .allNight : .countdown
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    figure
                    Text(caption)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink.secondary)
                }
                .id(mode)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(maxWidth: .infinity, minHeight: numeralSize * Theme.Proportion.readoutHeight)
                TonightBand()
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.step, value: mode)
        .accessibilityLabel("Sleep timer")
        .accessibilityValue("\(accessibilityValue). \(mixer.span(fadeSeconds: model.fadeSeconds, now: .now).spoken(startWord: mixer.startWord))")
        .accessibilityHint("Opens the timer dial")
    }

    @ViewBuilder private var figure: some View {
        switch mode {
        case .countdown:
            Text(NightFormat.countdown(mixer.remainingSeconds ?? 0))
                .font(Theme.Typeface.numeral(numeralSize))
                .monospacedDigit()
                .contentTransition(.numericText(countsDown: true))
                .animation(Motion.quick, value: mixer.remainingSeconds)
                .numeralStyle()
        case .allNight:
            Text("All night")
                .font(Theme.Typeface.numeral(numeralSize * Theme.Proportion.readoutWord))
                .numeralStyle()
        case .held:
            if let seconds = mixer.remainingSeconds {
                // The timer keeps its wall-clock end while the mix is paused by a call.
                Text(NightFormat.countdown(seconds))
                    .font(Theme.Typeface.numeral(numeralSize))
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
                    .animation(Motion.quick, value: seconds)
                    .numeralStyle()
            } else {
                Text("Paused")
                    .font(Theme.Typeface.numeral(numeralSize * Theme.Proportion.readoutWord))
                    .numeralStyle()
            }
        case .setting:
            Text(mixer.timerMinutes.map(String.init) ?? "∞")
                .font(Theme.Typeface.numeral(numeralSize))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(mixer.timerMinutes ?? 0)))
                .animation(Motion.level, value: mixer.timerMinutes)
                .numeralStyle()
        }
    }

    private var caption: String {
        switch mode {
        case .countdown: "until it fades out"
        case .allNight: "until you stop it"
        case .held: mixer.remainingSeconds == nil ? "press play to carry on" : "left on the timer, paused for now"
        case .setting: mixer.timerMinutes == nil ? "plays all night" : "minutes, then silence"
        }
    }

    private var accessibilityValue: String {
        switch mode {
        case .countdown: "\(NightFormat.duration(Double(mixer.remainingSeconds ?? 0))) until it fades out"
        case .allNight: "Plays until you stop it"
        case .held: mixer.remainingSeconds.map { "Paused, \(NightFormat.duration(Double($0))) left on the timer" } ?? "Paused"
        case .setting: mixer.timerMinutes == nil ? "Off, plays all night" : NightFormat.timer(mixer.timerMinutes)
        }
    }
}
