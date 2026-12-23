import SwiftUI

/// "What Is Face Yoga?": the capsule under the programme on the Exercise tab.
struct IntroBanner: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "sparkles").accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text(ArticlesConfig.intro.title).font(Theme.Typeface.headline)
                    Text("Read before you start").font(Theme.Typeface.caption).opacity(0.85)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 32, height: 32)
                    .background(Theme.onAccent, in: .circle)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.primaryButton)
            .background(Theme.accent, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
