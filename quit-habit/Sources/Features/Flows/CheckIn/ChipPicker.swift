import SwiftUI

/// Several chips up to a limit; once the limit is reached the others are disabled until one is
/// deselected.
struct ChipPicker: View {
    let options: [String]
    @Binding var selection: [String]
    let limit: Int

    var body: some View {
        WrapLayout(spacing: Theme.Spacing.xs) {
            ForEach(options, id: \.self) { option in
                let isSelected = selection.contains(option)
                ChoiceChip(title: option, isSelected: isSelected, isEnabled: isSelected || selection.count < limit) {
                    toggle(option)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func toggle(_ option: String) {
        if let index = selection.firstIndex(of: option) {
            selection.remove(at: index)
        } else if selection.count < limit {
            selection.append(option)
        }
    }
}
