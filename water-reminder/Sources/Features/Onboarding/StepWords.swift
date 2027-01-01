import SwiftUI

/// The question and one line that says why it is asked.
struct StepWords: View {
    let title: String
    let note: String
    @Environment(\.isUnderWater) private var isUnderWater

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(isUnderWater ? .white : Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(note)
                .font(Theme.Typeface.body)
                .foregroundStyle(isUnderWater ? .white : Theme.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
