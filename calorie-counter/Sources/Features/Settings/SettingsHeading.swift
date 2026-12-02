import SwiftUI

/// A Settings group's title in heavy type over a medium rule, like a section of the label.
struct SettingsHeading: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            LabelRule(weight: Theme.Rule.medium)
        }
    }
}
