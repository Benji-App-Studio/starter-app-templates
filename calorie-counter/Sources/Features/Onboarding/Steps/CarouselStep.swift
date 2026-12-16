import SwiftUI

/// Three swipeable cards before the questions start. The last page shows the Next button.
struct CarouselStep: View {
    let context: QuizContext
    @State private var page: Int? = 0
    @State private var dragging = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    private let pages: [(art: String, tint: Color, text: String)] = [
        ("spot-fruit-mix", Theme.mint, "Congrats on taking the first step!"),
        ("spot-breakfast", Theme.blush, "When it comes to food, finding what works for you makes all the difference."),
        ("spot-notebook", Theme.lemon, "You are unique, and so is your plan."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(pages.indices, id: \.self) { index in
                        VStack(spacing: Theme.Spacing.xl) {
                            Art(pages[index].art)
                                .padding(Theme.Spacing.xl)
                                .frame(width: 260, height: 260)
                                .background(pages[index].tint, in: .rect(cornerRadius: Theme.Radius.sheet))
                            Text(pages[index].text)
                                .font(Theme.Typeface.display)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, Theme.Spacing.xl)
                        }
                        .padding(.top, Theme.Spacing.xxl)
                        .containerRelativeFrame(.horizontal)
                        .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            .onScrollPhaseChange { _, phase in dragging = phase.isScrolling }
            PageDots(count: pages.count, current: page ?? 0)
        }
        .safeAreaInset(edge: .bottom) {
            // Earlier pages turn by themselves; the button only appears on the last one.
            BottomActionBar(title: (page ?? 0) == pages.count - 1 ? "Next" : nil, onBack: context.back,
                            onPrimary: context.next)
                .animation(Motion.quick, value: page)
        }
        .background(Theme.paper.ignoresSafeArea())
        // Pages turn by themselves every few seconds and wait while the person is swiping. With
        // VoiceOver on they stay put, so nothing moves out from under the reader.
        .task(id: page) {
            guard !voiceOver else { return }
            try? await Task.sleep(for: .seconds(3))
            guard !dragging, let current = page, current < pages.count - 1 else { return }
            withAnimation(reduceMotion ? nil : Motion.screen) { page = current + 1 }
        }
    }
}
