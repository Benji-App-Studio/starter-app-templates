import SwiftUI

/// Theme as three keys, the same pressed-key chips as the label suggestions on the Focus screen.
/// The group title names them, so the row is the chips alone.
struct AppearanceChips: View {
    @Binding var appearance: Appearance

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Appearance.allCases) { option in
                LabelChip(title: option.title, isSelected: option == appearance) {
                    appearance = option
                }
                .accessibilityLabel("Theme, \(option.title)")
            }
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
        .sensoryFeedback(.selection, trigger: appearance)
    }
}
