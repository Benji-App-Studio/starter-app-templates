import SwiftUI

/// Actions for the selected prints, in one tomato capsule above the tab bar: each icon sits over
/// its label, like the reference's dock.
struct SelectionDock: View {
    let count: Int
    let canEdit: Bool
    let canCopy: Bool
    let canPaste: Bool
    let isWorking: Bool
    let onEdit: () -> Void
    let onCopy: () -> Void
    let onPaste: () -> Void
    let onSave: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            item("Edit", "slider.horizontal.3", enabled: canEdit, action: onEdit)
            item("Copy look", "doc.on.doc", enabled: canCopy, action: onCopy)
            item("Paste look", "doc.on.clipboard", enabled: canPaste, action: onPaste)
            item("Save", "square.and.arrow.down", enabled: count > 0, action: onSave)
            item("Delete", "trash", enabled: count > 0, action: onDelete)
        }
        .overlay {
            if isWorking {
                ProgressView()
                    .tint(Theme.onAccent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.accent, in: .capsule)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.accent, in: .capsule)
        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .disabled(isWorking)
    }

    private func item(_ title: String, _ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(height: 22)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .opacity(enabled ? 1 : 0.45)
        .disabled(!enabled)
    }
}
