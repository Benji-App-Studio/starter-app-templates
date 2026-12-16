import SwiftUI

/// EXPENSES | INCOME as the editor's kind pills: soft fills with a coloured icon, the chosen one
/// ringed in its colour.
struct KindToggle: View {
    @Binding var kind: CategoryKind

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(CategoryKind.allCases) { option in
                KindPill(kind: option == .expense ? .expense : .income, isSelected: kind == option) {
                    kind = option
                }
            }
        }
        .frame(maxWidth: 300)
        .animation(Motion.quick, value: kind)
    }
}
