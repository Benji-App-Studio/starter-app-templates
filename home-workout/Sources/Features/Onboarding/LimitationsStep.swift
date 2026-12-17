import SwiftUI

/// Step 5: anything to work around, as switches in one group. Each one swaps the moves that strain
/// it, and the caption says how many moves change.
struct LimitationsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        StepScroll(title: "Anything to work around?", caption: caption) {
            GroupedRows {
                ForEach(Limitation.allCases) { limitation in
                    Toggle(isOn: $model.limitations[contains: limitation]) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(limitation.title)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                            Text(limitation.detail)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                    }
                }
            }
        }
        .animation(Motion.quick, value: model.limitations)
        .sensoryFeedback(.selection, trigger: model.limitations)
    }

    private var caption: String {
        if model.limitations.isEmpty { return "Turn on any that apply. Workouts adjust to fit." }
        let count = Workout.classic.moves(for: model.limitations).filter { $0.swapReason != nil }.count
        return count == 1 ? "1 move in Classic Seven will be swapped for you." : "\(count) moves in Classic Seven will be swapped for you."
    }
}
