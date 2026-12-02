import SwiftUI

/// Tonight's band under the timer figure: the mix's hues across the night, the fade at its end,
/// and the clock times it starts and goes silent.
struct TonightBand: View {
    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model

    var body: some View {
        // A clock, not an animation: the printed times move on once a minute while nothing runs.
        TimelineView(.everyMinute) { context in
            NightBand(
                hues: mixer.sounds.map { SoundLibrary.sound($0.id).hue },
                span: mixer.span(fadeSeconds: model.fadeSeconds, now: context.date),
                startWord: mixer.startWord,
                progress: mixer.timerProgress
            )
        }
    }
}
