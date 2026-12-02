import SwiftUI

/// The plan computed from the answers: the check-in line, the four starter habits as a small board
/// (tap a key to leave it out) and what it adds up to. Keys appear one by one as the plan builds.
struct PlanBoard: View {
    @Environment(AppModel.self) private var model
    let starters: [Starter]
    @Binding var kept: Set<Int>
    let built: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let checkin = model.checkin
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label("\(checkin.label) check-in, reminder at \(checkin.formatted), every day", systemImage: "bell.fill")
                .labelStyle(ChipLabelStyle())
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)

            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(starters.indices, id: \.self) { position in
                    StarterKey(
                        starter: starters[position],
                        isBuilt: position < built,
                        isKept: kept.contains(position)
                    ) {
                        toggle(position)
                    }
                }
            }

            Text(summary)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(kept.count)))
                .opacity(built >= starters.count ? 1 : 0)
        }
        .sensoryFeedback(.selection, trigger: kept)
    }

    private var summary: String {
        switch kept.count {
        case 0: "Start empty and add your own habits on Today."
        case 1: "1 habit, 7 check-ins a week. Edit it any time."
        default: "\(kept.count) habits, \(kept.count * 7) check-ins a week. Edit them any time."
        }
    }

    private func toggle(_ position: Int) {
        withAnimation(Motion.quick) {
            if kept.contains(position) {
                kept.remove(position)
            } else {
                kept.insert(position)
            }
        }
    }
}
