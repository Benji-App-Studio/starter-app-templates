import SwiftUI

/// A sheet of single-choice rows. Choosing one saves it and closes the sheet.
struct PickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let options: [PickerOption]
    let selectedID: String
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(options) { option in
                        OptionRow(label: option.label, hint: option.hint, symbol: option.symbol, isSelected: option.id == selectedID) {
                            choose(option.id)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.panel)
    }

    private func choose(_ id: String) {
        onSelect(id)
        dismiss()
    }
}
