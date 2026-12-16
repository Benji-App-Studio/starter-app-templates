import SwiftUI

/// A secondary action on a pale wash with tinted text: "Edit period" in pink, "Add note" in violet.
struct SoftButton: View {
    let title: String
    var symbol: String?
    var fill: Color = Theme.accentSoft
    var ink: Color = Theme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let symbol {
                    Image(systemName: symbol)
                }
                Text(title)
            }
            .font(Theme.Typeface.headline)
            .foregroundStyle(ink)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.softButton)
            .background(fill, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}
