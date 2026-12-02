import SwiftUI

/// Name what set the craving off. Optional: tapping the chosen row again clears it.
struct TriggerStep: View {
    let selection: String?
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Let this one pass")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text("Cravings rise and fall like a wave. Give this one a minute of slow breathing, then see where it is.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("What set it off?")
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(CravingTrigger.all) { trigger in
                            OptionRow(label: trigger.label, symbol: trigger.symbol, isSelected: trigger.id == selection) {
                                onSelect(trigger.id)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
