import SwiftData
import SwiftUI

/// Queues a "+50" for every goal reached since last seen, and wins the piggy-bank trophy.
/// Silent before the quit day: nothing is reached then.
struct GoalWatcher: View {
    @Environment(AppModel.self) private var model
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context

    var body: some View {
        SnapshotReader(tick: .seconds(30)) { math, snapshot in
            Color.clear
                .onChange(of: snapshot, initial: true) { check(math: math, snapshot: snapshot) }
        }
        .accessibilityHidden(true)
    }

    private func check(math: QuitMath, snapshot: ProgressSnapshot) {
        guard math.hasQuit else { return }
        if snapshot.money >= ProgramConfig.piggyTarget {
            TrophyAwarder.award(.piggy, in: context, celebrations: celebrations)
        }
        let fresh = GoalBook.reached(in: snapshot).filter { !model.seenGoals.contains($0.id) }
        guard !fresh.isEmpty else { return }
        for goal in fresh {
            celebrations.enqueue(.goal(goal))
        }
        model.seenGoals.formUnion(fresh.map(\.id))
    }
}
