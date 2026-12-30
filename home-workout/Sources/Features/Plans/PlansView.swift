import SwiftData
import SwiftUI

/// The second tab: the three plans (yours first) and every workout. Locked items open the paywall.
struct PlansView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [WorkoutSession]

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
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Plans")
            .navigationDestination(for: String.self) { id in
                if let workout = Workout.with(id: id) { WorkoutDetailView(workout: workout) }
            }
            .sensoryFeedback(.selection, trigger: model.goal)
        }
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
