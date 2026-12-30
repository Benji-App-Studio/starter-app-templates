import SwiftUI

/// "Featured today": a full-bleed hero at the top of Tests. The day's art fades into the paper,
/// then a centred badge, the title, time and length, and a gold "Take test" capsule.
struct FeaturedCard: View {
    let test: TestDefinition
    let open: (TestDefinition) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.featuredArt)
                .clipped()
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [Theme.paper.opacity(0), Theme.paper], startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Size.featuredArt * 0.45)
                }
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs + 2) {
                Text("FEATURED TODAY")
                    .font(Theme.Typeface.tiny)
                    .lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .kerning(0.6)
                    .foregroundStyle(Theme.Tint.skyInk)
                    .padding(.horizontal, Theme.Spacing.xs + 2)
                    .padding(.vertical, 3)
                    .background(Theme.Tint.sky, in: .capsule)
                Text(test.title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.xxs + 2) {
                    TagPill(text: "\(test.minutes) min")
                    TagPill(text: "\(test.questions.count) questions")
                }
                Button { open(test) } label: {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text(test.kind == .quiz ? "Take quiz" : "Take test")
                        Image(systemName: "chevron.right")
                            .font(.system(.caption, weight: .bold))
                    }
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onGold)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.tapTarget - 4)
                    .background(Theme.gold, in: .capsule)
                }
                .buttonStyle(PressStyle())
                .padding(.top, Theme.Spacing.xxs)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .offset(y: -Theme.Spacing.xl)
            .padding(.bottom, -Theme.Spacing.xl)
        }
    }
}
