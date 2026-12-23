import SwiftUI

/// A swipeable row of story cards with page dots under it.
struct TestimonialsStep: View {
    let title: String
    let onNext: () -> Void

    @State private var page: Int? = ShowcaseConfig.stories.first?.id

    var body: some View {
        StepScaffold(title: title) {
            VStack(spacing: Theme.Spacing.md) {
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        ForEach(ShowcaseConfig.stories) { story in
                            StoryCard(story: story)
                                .containerRelativeFrame(.horizontal)
                                .id(story.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $page)
                .scrollIndicators(.hidden)
                .scrollClipDisabled()

                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(ShowcaseConfig.stories) { story in
                        Circle()
                            .fill(story.id == page ? Theme.accent : Theme.track)
                            .frame(width: Theme.Spacing.xs, height: Theme.Spacing.xs)
                    }
                }
                .animation(Motion.quick, value: page)
                .accessibilityHidden(true)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .sensoryFeedback(.selection, trigger: page)
    }
}
