import SwiftUI

/// A plain text action with a full-height tap target: "Maybe later", "Keep coloring", "See All".
struct TextButton: View {
    let title: String
    var font = Theme.Typeface.callout.weight(.semibold)
    var tone = Theme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(font)
                .foregroundStyle(tone)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(minWidth: Theme.Size.tap, minHeight: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
