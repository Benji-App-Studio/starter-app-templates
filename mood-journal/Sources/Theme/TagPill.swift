import SwiftUI

/// A small read-only label: test tags, minutes and question counts.
struct TagPill: View {
    let text: String
    var symbol: String?
    /// A pastel fill with its dark ink; nil is the quiet grey pill.
    var tint: (fill: Color, ink: Color)?

    /// The pastel pairs the onboarding cards cycle through.
    static let tints: [(fill: Color, ink: Color)] = [
        (Theme.Tint.rose, Theme.Tint.roseInk), (Theme.plumTint, Theme.plum), (Theme.Tint.sage, Theme.Tint.sageInk),
    ]

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            if let symbol {
                Image(systemName: symbol).imageScale(.small)
            }
            Text(text)
        }
        .font(Theme.Typeface.tiny)
        // Chips stay one line; past the first accessibility size they stop growing.
        .lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .foregroundStyle(tint?.ink ?? Theme.secondary)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(tint?.fill ?? Theme.fill, in: .capsule)
    }
}
