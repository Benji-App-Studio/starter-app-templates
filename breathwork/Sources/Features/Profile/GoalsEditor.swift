import SwiftUI

/// Change the goals picked in onboarding. They decide the daily breath and "For your goals".
struct GoalsEditor: View {
    @Environment(Profile.self) private var profile

    var body: some View {
        List {
            Section {
                ForEach(Goal.allCases) { goal in
                    let on = profile.goals.contains(goal)
                    Button {
                        if let index = profile.goals.firstIndex(of: goal) {
                            profile.goals.remove(at: index)
                        } else {
                            profile.goals.append(goal)
                        }
                    } label: {
                        HStack {
                            Label(goal.title, systemImage: goal.symbol)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Image(systemName: on ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(on ? Theme.accent : Theme.muted)
                                .contentTransition(.symbolEffect(.replace))
                        }
                    }
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            } footer: {
                Text("Your daily breath is now \(profile.dailyExercise.name).")
            }
        }
        .scrollContentBackground(.hidden)
        .background(PageBackground())
        .navigationTitle("Goals")
        .sensoryFeedback(.selection, trigger: profile.goals)
    }
}
