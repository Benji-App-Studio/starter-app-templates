import SwiftUI

/// The category as a small tinted label, with the reading time beside it when there is room.
struct GuideTag: View {
    let category: GuideCategory
    var minutes: Int?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(category.title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(category.tint, in: .rect(cornerRadius: 4))
            if let minutes {
                Text("\(minutes) min read")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}
