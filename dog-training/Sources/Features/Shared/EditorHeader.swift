import SwiftUI

/// The top of a full-height editor sheet: a chevron-down to close, the title centred, and a white
/// Save pill that stays muted until the form can be saved (or an empty slot, to keep the title
/// centred, when the editor saves from the bottom).
struct EditorHeader: View {
    let title: String
    var saveTitle = "Save"
    var canSave = true
    let onClose: () -> Void
    /// Nil when the editor saves from a button at the bottom instead.
    var onSave: (() -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ChromeButton(symbol: "chevron.down", label: "Close", action: onClose)
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            if let onSave {
                Button(action: onSave) {
                    Text(saveTitle)
                        .font(Theme.Typeface.callout.weight(.bold))
                        .foregroundStyle(canSave ? Theme.accent : Theme.muted)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.chrome)
                        .background(Theme.surface, in: .capsule)
                        .overlay { Capsule().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline) }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                .disabled(!canSave)
            } else {
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
