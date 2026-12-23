import SwiftUI

/// Today's workout: its icon and name, a short description, Start, and every move with the
/// partner's pose. Tapping a move opens its form tip.
struct TodayCard: View {
    let trainer: Trainer
    @Environment(AppModel.self) private var model
    @State private var info: Move?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let workout = trainer.todaysWorkout
        let moves = workout.moves(for: model.limitations)
        let rounds = model.startingRounds
        let swaps = moves.filter { $0.swapReason != nil }.count
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            header(workout)
            Text("\(workout.summary). \(moves.count) moves, about \(model.timing.minutes(moves: moves.count, rounds: rounds)) minutes\(rounds > 1 ? " over \(rounds) rounds" : "").")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if swaps > 0 {
                Label(swaps == 1 ? "1 move swapped for you" : "\(swaps) moves swapped for you", systemImage: "arrow.triangle.swap")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            PrimaryButton(title: trainer.doneToday ? "Go again" : "Start workout", systemImage: "play.fill") {
                model.launch = trainer.launch(workout, rounds: rounds)
            }
            Text("Moves")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.sm)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.xxs) {
                ForEach(moves) { move in
                    Button { info = move } label: {
                        if typeSize.isAccessibilitySize {
                            // The name takes the full width; the length goes under it.
                            VStack(alignment: .leading, spacing: 2) {
                                Text(move.exercise.title)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.leading)
                                Text(move.swapReason == nil ? "\(model.timing.work)s" : "\(model.timing.work)s, swapped")
                                    .font(Theme.Typeface.callout.monospacedDigit())
                                    .foregroundStyle(Theme.secondary)
                            }
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
                            .contentShape(.rect)
                        } else {
                            HStack(spacing: Theme.Spacing.md) {
                                PartnerArt(partner: model.partner, pose: move.exercise.rawValue, stage: false)
                                    .frame(width: 52, height: 52)
                                Text(move.exercise.title)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: Theme.Spacing.xs)
                                if move.swapReason != nil {
                                    Image(systemName: "arrow.triangle.swap")
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.muted)
                                        .accessibilityLabel("Swapped")
                                }
                                Text("\(model.timing.work)s")
                                    .font(Theme.Typeface.callout.monospacedDigit())
                                    .foregroundStyle(Theme.secondary)
                            }
                            .frame(minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                        }
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityHint("Shows how to do it")
                }
            }
            NavigationLink(value: workout.id) {
                HStack {
                    Text("Rounds and workout details")
                        .font(Theme.Typeface.callout.weight(.semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.hero))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.hero).strokeBorder(Theme.hairline)
        }
        .sheet(item: $info) { move in
            MoveInfoSheet(move: move, partner: model.partner)
        }
    }

    /// Icon, name and status. Side by side normally; stacked at the largest text sizes so the
    /// name never breaks mid-word.
    @ViewBuilder
    private func header(_ workout: Workout) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Theme.Spacing.md))
        layout {
            Image(systemName: workout.symbol)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 56, height: 56)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                HStack(spacing: Theme.Spacing.xxs) {
                    if trainer.doneToday {
                        Image(systemName: "checkmark.circle.fill").accessibilityHidden(true)
                    }
                    Text(status)
                }
                .font(Theme.Typeface.callout)
                .foregroundStyle(trainer.doneToday ? Theme.done : Theme.secondary)
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
        }
    }

    private var status: String {
        if trainer.doneToday { return "Done for today" }
        return trainer.isWorkoutDay ? "Today" : "Rest day, if you want it"
    }
}
