import SwiftUI

/// "How do you feel?" eight faces, one at most; tapping the chosen one again clears it.
struct MoodPicker: View {
    @Binding var selection: CravingMood?
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 4)

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            FlowQuestion(text: "How do you feel?")
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(CravingMood.allCases) { mood in
                    FaceTile(title: mood.title, art: mood.art, isSelected: selection == mood) {
                        selection = selection == mood ? nil : mood
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
