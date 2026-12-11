import SwiftUI

/// Actions for the selected prints, pinned above the tab bar.
struct SelectionDock: View {
    let count: Int
    let isSaving: Bool
    let onSave: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(count == 0 ? "Select prints" : "\(count) selected")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(count)))
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onSave) {
                if isSaving {
                    ProgressView().frame(width: Theme.Size.tap, height: Theme.Size.tap)
                } else {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .frame(minHeight: Theme.Size.tap)
                }
            }
            .disabled(count == 0 || isSaving)
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
                    .frame(minHeight: Theme.Size.tap)
            }
            .disabled(count == 0 || isSaving)
        }
        .font(Theme.Typeface.callout.weight(.semibold))
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(Theme.hairline))
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
