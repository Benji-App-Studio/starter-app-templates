import SwiftUI

/// Words that fill a text field in one tap; the chip matching the text shows selected and
/// tapping it again clears the field.
struct SuggestionChips: View {
    let options: [String]
    @Binding var text: String

    var body: some View {
        WrapLayout(spacing: Theme.Spacing.xs) {
            ForEach(options, id: \.self) { option in
                ChoiceChip(title: option, isSelected: text == option) {
                    text = text == option ? "" : option
                }
            }
        }
        .sensoryFeedback(.selection, trigger: text)
    }
}
