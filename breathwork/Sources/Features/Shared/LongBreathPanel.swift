import SwiftUI

/// The words and the brass rule of one long breath out. The pointer stops where you stopped.
struct LongBreathPanel: View {
    let measure: LongBreath

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            TimelineView(.animation(paused: measure.step != .out)) { _ in
                VStack(spacing: Theme.Spacing.lg) {
                    words
                    BrassRule(seconds: measure.running)
                }
            }
        }
        .foregroundStyle(Theme.ink)
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            switch measure.step {
            case .ready:
                Text("One long breath out").font(Theme.Typeface.display)
                detail("How many seconds does it take you? Sit easy, and let go as soon as it stops being nice.")
            case .breatheIn:
                Text("Breathe in").font(Theme.Typeface.display)
                detail("Slowly, until you are full.")
            case .press:
                Text("Press the pad and breathe out").font(Theme.Typeface.title)
                detail(measure.wasShort ? "That was only a touch. Keep your finger there as long as you breathe out." : "Keep your finger there as long as you breathe out.")
            case .out:
                Text(Formats.seconds(measure.running)).font(Theme.Typeface.hero.monospacedDigit())
                detail("Slowly. Lift your finger when you are empty.")
            case .done:
                Text("\(Formats.seconds(measure.seconds)) seconds").font(Theme.Typeface.display.monospacedDigit())
                detail("This is your own number. There is no right or wrong one.")
            }
        }
        .multilineTextAlignment(.center)
        // On a small iPhone with very large text the title gets smaller before it is cut off.
        .minimumScaleFactor(0.5)
        .frame(minHeight: 84, alignment: .top)
    }

    private func detail(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
