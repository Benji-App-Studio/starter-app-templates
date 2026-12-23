import SwiftUI

/// A related article under "More articles": square thumbnail, serif title and its tag.
struct GuideMoreRow: View {
    let guide: Guide
    @ScaledMetric(relativeTo: .title3) private var thumb: CGFloat = 104

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Color.clear
                .frame(width: thumb, height: thumb)
                .overlay {
                    Image(guide.art)
                        .resizable()
                        .scaledToFill()
                }
                .clipShape(.rect(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(guide.title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                GuideTag(category: guide.category)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
