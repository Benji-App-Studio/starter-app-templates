import SwiftUI

/// A secondary action: text in the accent, at least a full tap target tall.
struct QuietButton: View {
    let title: String
    var color: Color = Theme.secondary
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(Theme.Typeface.label)
            .foregroundStyle(color)
            .frame(minHeight: Theme.Size.tapTarget)
            .padding(.horizontal, Theme.Spacing.xs)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }
}
