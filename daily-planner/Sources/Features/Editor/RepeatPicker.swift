import SwiftUI

/// Once, Daily, Weekly, Monthly. Anything but Once is Pro; a locked choice opens the paywall.
struct RepeatPicker: View {
    @Binding var selection: RepeatRule
    let color: Color
    let locked: Bool
    let onLocked: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(RepeatRule.allCases) { rule in
                let isLocked = locked && rule != .once
                ChoiceChip(title: rule.title, isSelected: selection == rule, color: color, locked: isLocked) {
                    if isLocked { onLocked() } else { selection = rule }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
