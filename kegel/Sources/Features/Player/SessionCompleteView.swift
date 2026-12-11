import SwiftData
import SwiftUI

/// The end of a routine: saves it once, then shows time, reps and the level.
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
            ArtPlate(name: routine.kind == .breathing ? "artBreath" : (routine.kind == .fitness ? "artFitness" : "artAfter"),
                     height: Theme.Size.heroArt)
                .scaleEffect(shown || reduceMotion ? 1 : 0.96)
                .opacity(shown ? 1 : 0)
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
        withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion) ?? .linear(duration: 0)) { shown = true }
        guard !saved else { return }
        context.insert(SessionRecord(kind: routine.kind, slot: routine.slot, title: routine.title,
                                     seconds: seconds, reps: routine.reps, level: routine.level))
        try? context.save()
        saved = true
    }
}
