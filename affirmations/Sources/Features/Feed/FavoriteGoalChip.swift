import SwiftUI

/// The first-session goal at the top of the feed: a heart, "2/5" and a thin track.
struct FavoriteGoalChip: View {
    let count: Int
    let lightText: Bool

    static let goal = 5

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "heart")
            Text("\(count)/\(Self.goal)")
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(count)))
            Capsule()
                .fill(.primary.opacity(0.25))
                .frame(width: 64, height: 4)
                .overlay(alignment: .leading) {
                    Capsule()
                        .frame(width: 64 * CGFloat(count) / CGFloat(Self.goal), height: 4)
                }
        }
        .font(Theme.Typeface.label)
        .foregroundStyle(lightText ? Color.white : Color(hex: 0x1D2B22))
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(height: 30)
        .glassEffect(.regular.tint(lightText ? .black.opacity(0.25) : .white.opacity(0.3)), in: .capsule)
        .animation(Motion.value, value: count)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(count) of \(Self.goal) favorites to set up your feed")
    }
}
