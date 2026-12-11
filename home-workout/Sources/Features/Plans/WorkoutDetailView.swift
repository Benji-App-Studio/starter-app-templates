import SwiftUI

/// One workout before it starts: every move (with swaps named), rounds, partner, and Start.
struct WorkoutDetailView: View {
    let workout: Workout
    @Environment(AppModel.self) private var model
    @State private var rounds = 1

    private var isUnlocked: Bool { workout.isFree || model.entitled }

    var body: some View {
        @Bindable var model = model
        let moves = workout.moves(for: model.limitations)
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(workout.summary)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                    Text("\(moves.count) moves, about \(model.timing.minutes(moves: moves.count, rounds: rounds)) min")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .animation(Motion.quick, value: rounds)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section("Setup") {
                Picker("Partner", selection: $model.partner) {
                    ForEach(Partner.allCases) { Text($0.name).tag($0) }
                }
                Stepper(value: $rounds, in: 1...3) {
                    LabeledContent("Rounds") {
                        HStack(spacing: Theme.Spacing.xxs) {
                            if !model.entitled { Image(systemName: "lock.fill").font(.caption) }
                            Text("\(rounds)").monospacedDigit().contentTransition(.numericText())
                        }
                    }
                }
            }

            Section("Moves") {
                ForEach(moves) { move in
                    MoveRow(move: move, partner: model.partner, timing: model.timing)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(workout.title)
        .onAppear { rounds = model.entitled ? model.level.defaultRounds : 1 }
        .onChange(of: rounds) { _, value in
            if value > 1 && !model.entitled {
                rounds = 1
                model.requestPro()
            }
        }
        .safeAreaInset(edge: .bottom) {
            Group {
                if isUnlocked {
                    PrimaryButton(title: "Start workout") {
                        model.launch = Trainer(model: model, sessions: []).launch(workout, rounds: rounds)
                    }
                } else {
                    PrimaryButton(title: "Unlock with Pro") { model.requestPro() }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .sensoryFeedback(.selection, trigger: rounds)
    }
}
