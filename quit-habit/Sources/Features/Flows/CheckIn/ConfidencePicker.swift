import SwiftUI

/// Five steps of confidence shown as weather, or "I prefer not to answer today".
struct ConfidencePicker: View {
    @Binding var selection: Confidence?
    @Binding var prefersNot: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            (selection?.art ?? .weatherCloudy).image
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.trophyLarge)
                .opacity(selection == nil ? Theme.Fade.locked : 1)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Confidence.allCases.reversed()) { level in
                    AnswerRow(title: level.title, isSelected: selection == level) {
                        selection = level
                        prefersNot = false
                    }
                }
            }
            ChoiceChip(title: "I prefer not to answer today", isSelected: prefersNot) {
                prefersNot.toggle()
                if prefersNot { selection = nil }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .sensoryFeedback(.selection, trigger: prefersNot)
    }
}
