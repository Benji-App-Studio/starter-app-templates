import SwiftUI

/// Three swipeable cards before the questions start. The last page shows the Next button.
struct CarouselStep: View {
    let context: QuizContext
    @State private var page: Int? = 0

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
            PageDots(count: pages.count, current: page ?? 0)
        }
        .safeAreaInset(edge: .bottom) {
            BottomActionBar(title: (page ?? 0) == pages.count - 1 ? "Next" : "Continue", onBack: context.back) {
                if let current = page, current < pages.count - 1 {
                    withAnimation(Motion.screen) { page = current + 1 }
                } else {
                    context.next()
                }
            }
        }
        .background(Theme.paper.ignoresSafeArea())
    }
}
