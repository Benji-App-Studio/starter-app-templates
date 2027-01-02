import SwiftUI

/// Once, or again and again (Pro). Someone who already has a repeat can always keep or stop it.
struct RepeatCard: View {
    @Binding var draft: TaskDraft
    let wasRepeat: RepeatRule
    let onLocked: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Comes back").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            FlowLayout {
                ForEach(RepeatRule.allCases) { rule in
                    let locked = !model.entitled && rule != .once && rule != wasRepeat
                    ChoiceChip(title: rule.title, isSelected: draft.repeatRule == rule, color: draft.color.color, locked: locked) {
                        if locked { onLocked() } else { draft.repeatRule = rule }
                    }
                }
            }
            if draft.repeatRule == .monthly, draft.dayOfMonth > 28 {
                Text("In a shorter month it hangs on the last day.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card()
    }
}
