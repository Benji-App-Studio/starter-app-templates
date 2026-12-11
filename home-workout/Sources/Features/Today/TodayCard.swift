import SwiftUI

/// Today's workout with the partner in its first pose and one Start button.
struct TodayCard: View {
    let trainer: Trainer
    @Environment(AppModel.self) private var model

    var body: some View {
        let workout = trainer.todaysWorkout
        let moves = workout.moves(for: model.limitations)
        let rounds = model.entitled ? model.level.defaultRounds : 1
        let swaps = moves.filter { $0.swapReason != nil }.count
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                Text(eyebrow)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(trainer.doneToday ? Theme.done : Theme.accent)
                Spacer()
                if trainer.doneToday {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.done)
                        .accessibilityHidden(true)
                }
            }
            PartnerArt(partner: model.partner, pose: moves.first?.exercise.rawValue ?? "ready")
                .frame(height: 200)
                .frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(workout.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                Text("\(moves.count) moves, about \(model.timing.minutes(moves: moves.count, rounds: rounds)) min\(rounds > 1 ? ", \(rounds) rounds" : "")")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                if swaps > 0 {
                    Label("\(swaps) moves swapped for you", systemImage: "arrow.triangle.swap")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            PrimaryButton(title: trainer.doneToday ? "Go again" : "Start workout") {
                model.launch = trainer.launch(workout, rounds: rounds)
            }
            NavigationLink(value: workout.id) {
                Text("See the moves")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            }
        }
        .card(padding: Theme.Spacing.lg)
    }

    private var eyebrow: String {
        if trainer.doneToday { return "Done for today" }
        return trainer.isWorkoutDay ? "Today's workout" : "Rest day, if you want it"
    }
}
