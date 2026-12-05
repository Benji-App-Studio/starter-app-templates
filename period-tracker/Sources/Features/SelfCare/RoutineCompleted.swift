import SwiftUI

/// The end of a routine: Posy cheering and what was done.
struct RoutineCompleted: View {
    let routine: Routine
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Mascot(pose: .cheer, size: Theme.Size.heroArt)
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
            Text("Well done!")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
            Text("\(routine.title) · \(routine.minutes) min\nSaved to today's log.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            Spacer()
            PrimaryButton(title: "Done", action: onDone)
        }
    }
}
