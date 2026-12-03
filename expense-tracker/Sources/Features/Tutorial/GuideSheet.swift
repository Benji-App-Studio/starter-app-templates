import SwiftUI

/// A guide's numbered steps.
struct GuideSheet: View {
    let guide: TutorialContent.Guide
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ScriptTitle(guide.title)
                    ForEach(Array(guide.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Text(index + 1, format: .number)
                                .font(Theme.Typeface.headline.monospacedDigit())
                                .foregroundStyle(Theme.accent)
                                .frame(width: 24, alignment: .leading)
                            Text(step)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        DashedRule()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .sheetBar("Guide") { dismiss() }
        }
        .presentationDetents([.medium, .large])
    }
}
