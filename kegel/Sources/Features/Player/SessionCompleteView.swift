import SwiftData
import SwiftUI

/// The end of a routine: saves it once, then shows the bronze medal, time, reps and the level.
struct SessionCompleteView: View {
    let routine: Routine
    let seconds: Int
    let onDone: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var saved = false
    @State private var shown = false

    var body: some View {
        StepScaffold(buttonTitle: "Done", onButton: onDone) {
            Theme.stage
                .frame(height: Theme.Size.heroArt)
                .overlay {
                    RadialGradient(colors: [Theme.accent.opacity(0.35), .clear], center: .center,
                                   startRadius: 0, endRadius: Theme.Size.heroArt / 2)
                }
                .overlay {
                    Image(decorative: "artMedal")
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.lg)
                        .scaleEffect(shown || reduceMotion ? 1 : Motion.arrivalScale)
                        .opacity(shown ? 1 : 0)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .accessibilityHidden(true)
            StepHeader(title: "Session complete", subtitle: "\(routine.title) is in the book. Nice work.")
            HStack(spacing: Theme.Spacing.sm) {
                StatTile(value: Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond)), label: "Time", symbol: "clock")
                StatTile(value: "\(routine.reps)", label: routine.kind == .breathing ? "Breaths" : "Reps", symbol: "repeat")
                StatTile(value: "\(routine.level)", label: "Level", symbol: "chart.bar.fill")
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background)
        .sensoryFeedback(.success, trigger: saved) { _, new in new }
        .onAppear(perform: save)
    }

    private func save() {
        withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { shown = true }
        guard !saved else { return }
        context.insert(SessionRecord(kind: routine.kind, slot: routine.slot, title: routine.title,
                                     seconds: seconds, reps: routine.reps, level: routine.level))
        try? context.save()
        saved = true
    }
}
