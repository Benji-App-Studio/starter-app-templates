import SwiftUI

/// Counter before anything has started: the same screen waiting at 0. The start card leads, right
/// under the title, since starting is the one thing to do here; below it the panel shows the empty
/// ring and the route with the first marker ahead, and the figures show what the first month and
/// year keep.
struct CounterIdle: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let profile = model.profile
        let habit = profile.habit.habit
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Masthead(title: habit.freeLabel, subtitle: "Not started yet")
                StartCard()
                CounterPanel(startedAt: nil, elapsed: 0, habit: habit)
                IdleStats(profile: profile)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
    }
}
