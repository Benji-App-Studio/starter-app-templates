import SwiftUI

/// Small tinted chips that wrap onto new lines.
struct FlowChips: View {
    let items: [String]
    let color: Color

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.xs) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(color)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(color.opacity(0.14), in: .capsule)
            }
        }
    }
}
