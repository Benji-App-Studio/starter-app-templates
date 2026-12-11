import SwiftUI

/// Step 13: four short lessons, swiped through like pages. Continue goes to the next page, then on.
struct LessonsStep: View {
    let onContinue: () -> Void

    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let lessons = OnboardingConfig.lessons

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            TabView(selection: $page) {
                ForEach(Array(lessons.enumerated()), id: \.offset) { index, lesson in
                    ScrollView {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                            ArtPlate(name: lesson.art, height: Theme.Size.heroArt + Theme.Spacing.section)
                            StepHeader(title: lesson.title, subtitle: lesson.body)
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.md)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            PageDots(count: lessons.count, current: page)
            PrimaryButton(title: page < lessons.count - 1 ? "Next" : "Continue") {
                if page < lessons.count - 1 {
                    withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { page += 1 }
                } else {
                    onContinue()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .sensoryFeedback(.selection, trigger: page)
    }
}
