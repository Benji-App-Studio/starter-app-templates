import SwiftUI

/// Step 5: anything to work around. Each choice swaps the moves that strain it, and the workout says so.
struct LimitationsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        StepScroll {
            StepTitle(title: "Anything to work around?", subtitle: "Pick all that apply. Rally swaps in gentler moves.")
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Limitation.allCases) { limitation in
                    OptionRow(title: limitation.title, subtitle: limitation.detail, symbol: limitation.symbol,
                              isSelected: model.limitations.contains(limitation), isSquare: true) {
                        if model.limitations.contains(limitation) {
                            model.limitations.remove(limitation)
                        } else {
                            model.limitations.insert(limitation)
                        }
                    }
                }
                OptionRow(title: "None of these", symbol: "checkmark.seal", isSelected: model.limitations.isEmpty, isSquare: true) {
                    model.limitations = []
                }
            }
            if !model.limitations.isEmpty {
                Text("\(swapCount) moves in Classic Seven will be swapped for you.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: model.limitations)
        .sensoryFeedback(.selection, trigger: model.limitations)
    }

    private var swapCount: Int {
        Workout.classic.moves(for: model.limitations).filter { $0.swapReason != nil }.count
    }
}
