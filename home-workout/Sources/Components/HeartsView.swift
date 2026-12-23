import SwiftUI

/// The month's hearts: filled ones left, outlined ones spent.
struct HeartsView: View {
    let hearts: Int
    var size: CGFloat = Theme.Size.heart

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<Streak.heartsPerMonth, id: \.self) { index in
                Image(systemName: index < hearts ? "heart.fill" : "heart")
                    .font(.system(size: size, weight: .semibold))
                    .foregroundStyle(index < hearts ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
            }
        }
        .animation(Motion.value, value: hearts)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(hearts) of \(Streak.heartsPerMonth) hearts left this month")
    }
}
