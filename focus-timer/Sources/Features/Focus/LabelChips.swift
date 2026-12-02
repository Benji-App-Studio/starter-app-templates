import SwiftUI

/// Suggested labels in a strip that scrolls to the screen edge but rests on the gutter.
struct LabelChips: View {
    let suggestions: [String]
    @Binding var label: String
    @State private var taps = 0

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(suggestions, id: \.self) { suggestion in
                    LabelChip(title: suggestion, isSelected: suggestion == label) {
                        label = suggestion == label ? "" : suggestion
                        taps += 1
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -Theme.Spacing.gutter)
        .sensoryFeedback(.selection, trigger: taps)
    }
}
