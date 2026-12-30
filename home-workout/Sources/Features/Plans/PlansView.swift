import SwiftData
import SwiftUI

/// The second tab: the three plans (yours first), the workouts you made, and every bundled one.
/// Locked items open the paywall.
struct PlansView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [WorkoutSession]
    @Query(sort: \OwnWorkout.createdAt) private var own: [OwnWorkout]
    @State private var showsEditor = false

    var body: some View {
        let trainer = Trainer(model: model, sessions: sessions)
        NavigationStack {
            List {
                Section {
                    if model.entitled {
                        PlanCard(plan: trainer.plan, isCurrent: true, trainer: trainer)
                    } else {
                        Button { model.requestPro() } label: {
                            PlanCard(plan: trainer.plan, isCurrent: true, trainer: trainer)
                        }
                        .buttonStyle(PressStyle())
                    }
                    ForEach(WorkoutPlan.all.filter { $0.goal != model.goal }) { plan in
                        Button {
                            if model.entitled {
                                model.goal = plan.goal
                                model.planStart = Calendar.current.startOfDay(for: .now)
                            } else {
                                model.requestPro()
                            }
                        } label: {
                            PlanCard(plan: plan, isCurrent: false, trainer: trainer)
                        }
                        .buttonStyle(PressStyle())
                    }
                } header: {
                    header("Four-week plans")
                } footer: {
                    Text(model.entitled ? "Switching plans starts the new one today." : "Plans are part of \(AppConfig.name) Pro. The Classic Seven is always free.")
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: Theme.Spacing.xs, leading: 0, bottom: Theme.Spacing.xs, trailing: 0))
                .listRowSeparator(.hidden)

                Section {
                    ForEach(own) { item in
                        NavigationLink(value: item.workout.id) { WorkoutRow(workout: item.workout, isLocked: false) }
                    }
                    Button(action: makeOwn) { newRow }
                } header: {
                    header("Your workouts")
                } footer: {
                    if !model.entitled {
                        Text("One workout of your own is free. \(AppConfig.name) Pro has no limit.")
                    }
                }
                .listRowBackground(Theme.surface)

                Section {
                    ForEach(Workout.all) { workout in
                        if trainer.isUnlocked(workout) {
                            NavigationLink(value: workout.id) { WorkoutRow(workout: workout, isLocked: false) }
                        } else {
                            Button { model.requestPro() } label: { WorkoutRow(workout: workout, isLocked: true) }
                        }
                    }
                } header: {
                    header("All workouts")
                }
                .listRowBackground(Theme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Plans")
            .navigationDestination(for: String.self) { WorkoutPage(id: $0) }
            .sheet(isPresented: $showsEditor) { OwnWorkoutEditor() }
            .sensoryFeedback(.selection, trigger: model.goal)
        }
    }

    private var needsPro: Bool { !model.entitled && own.count >= OwnWorkout.freeLimit }

    private func makeOwn() {
        if needsPro {
            model.requestPro()
        } else {
            showsEditor = true
        }
    }

    private var newRow: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: "plus")
                .font(.body.weight(.bold))
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accent, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(own.isEmpty ? "Make your own workout" : "Make another workout")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Pick the moves and put them in order")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            if needsPro {
                Image(systemName: "lock.fill").foregroundStyle(Theme.muted).accessibilityLabel("Pro")
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .contentShape(.rect)
    }

    /// The same section title as on Progress.
    private func header(_ title: String) -> some View {
        Text(title)
            .font(.title3.weight(.bold))
            .foregroundStyle(Theme.ink)
            .textCase(nil)
            .accessibilityAddTraits(.isHeader)
            .listRowInsets(EdgeInsets(top: Theme.Spacing.md, leading: 0, bottom: Theme.Spacing.xs, trailing: 0))
    }
}
