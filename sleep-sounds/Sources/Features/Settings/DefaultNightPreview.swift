import SwiftUI

/// The default night drawn before its settings: a mix from your answers started now, with the
/// default timer and fade-out, as the same band of light the mixer shows. Changing either setting
/// below redraws it, so each one shows what it does.
struct DefaultNightPreview: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        // A clock, not an animation: the printed times move on once a minute.
        TimelineView(.everyMinute) { context in
            let span = NightSpan(start: context.date, timerMinutes: model.timerMinutes, fadeSeconds: model.fadeSeconds)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("A mix you start now")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                NightBand(
                    hues: NightPlanner.plan(for: model.answers).sounds.map { SoundLibrary.sound($0.id).hue },
                    span: span,
                    startWord: "From"
                )
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("A mix you start now")
            .accessibilityValue(span.spoken(startWord: "From"))
        }
        .animation(Motion.level, value: model.timerMinutes)
        .animation(Motion.level, value: model.fadeSeconds)
    }
}
