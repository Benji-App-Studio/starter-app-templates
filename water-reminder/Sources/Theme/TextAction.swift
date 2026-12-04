import SwiftUI

/// A small uppercase text button: SKIP, SEE ALL, CHANGE ORDER.
struct TextAction: View {
    let title: String
    var color: Color = Theme.secondary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.tinyLabel)
                .tracking(0.6)
                .foregroundStyle(color)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
