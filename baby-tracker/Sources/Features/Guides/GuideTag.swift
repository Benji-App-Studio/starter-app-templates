import SwiftUI

struct GuideTag: View {
    let category: GuideCategory
    let minutes: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(category.title.uppercased())
                .font(Theme.Typeface.micro.weight(.bold))
                .kerning(0.6)
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, 2)
                .background(Theme.accent.opacity(0.12), in: .capsule)
            Text("\(minutes) min read")
                .font(Theme.Typeface.micro)
                .foregroundStyle(Theme.muted)
        }
    }
}
