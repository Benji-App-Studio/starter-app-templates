import SwiftUI

/// "How do you feel?" eight faces, one at most; tapping the chosen one again clears it.
struct MoodPicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: CravingMood?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            FlowQuestion(text: "How do you feel?")
            EvenGrid(columns: typeSize.isAccessibilitySize ? 2 : 4, spacing: Theme.Spacing.xs) {
                ForEach(CravingMood.allCases) { mood in
                    FaceTile(title: mood.title, art: mood.art, isSelected: selection == mood, fillsHeight: true) {
                        selection = selection == mood ? nil : mood
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
