import SwiftUI

/// A read as swipeable pages, with progress bars on top like stories, ending with "Was it helpful?".
struct ArticleReader: View {
    let article: Article
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var feedback: Bool?

    private var pageCount: Int { article.slides.count + 2 }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Capsule()
                        .fill(index <= page ? Theme.ink : Theme.ink.opacity(0.15))
                        .frame(height: 3)
                }
            }
            .animation(Motion.quick, value: page)
            .accessibilityHidden(true)
            HStack {
                Text(article.section.uppercased())
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.muted)
                Spacer()
                CloseButton { dismiss() }
            }
            TabView(selection: $page) {
                titlePage.tag(0)
                ForEach(Array(article.slides.enumerated()), id: \.offset) { index, slide in
                    Text(slide)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                        .tag(index + 1)
                }
                feedbackPage.tag(pageCount - 1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            PrimaryButton(title: page == pageCount - 1 ? "Done" : "Next") {
                if page == pageCount - 1 {
                    dismiss()
                } else {
                    withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { page += 1 }
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .background(article.color.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: page)
        .sensoryFeedback(.success, trigger: feedback) { _, new in new != nil }
    }

    private var titlePage: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Spacer()
            Text(article.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
            Mascot(pose: article.pose, size: Theme.Size.stepArt)
                .frame(maxWidth: .infinity)
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var feedbackPage: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Mascot(pose: .heart, size: Theme.Size.smallArt * 1.5)
            Text("Was it helpful?")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.sm) {
                Chip(title: "Yes", symbol: "hand.thumbsup", isSelected: feedback == true) { feedback = true }
                Chip(title: "Not really", symbol: "hand.thumbsdown", isSelected: feedback == false) { feedback = false }
            }
            Text("Thanks, that helps us pick what to write next.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .opacity(feedback == nil ? 0 : 1)
                .accessibilityHidden(feedback == nil)
                .animation(Motion.quick, value: feedback)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
