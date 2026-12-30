import SwiftUI

/// "Choose tests that pique your interest!": a stack of test cards to swipe right (like) or left
/// (pass), or decide with the thumbs. Liked tests wait first in line on the Tests tab.
struct SwipeTestsStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.onboardingDots) private var dots
    @Binding var index: Int
    let next: () -> Void
    @State private var drag: CGSize = .zero
    @State private var decided = 0
    /// The drag is past the like or pass threshold; felt as a light tap before release.
    @State private var pastThreshold = false

    private let tests = TestCatalog.tests(OnboardingConfig.swipeTests)
    private let threshold: CGFloat = 110

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            OnboardingTitle(title: OnboardingConfig.testsTitle, message: OnboardingConfig.testsBody)
                .padding(.horizontal, Theme.Spacing.gutter)
            ZStack {
                ForEach(Array(tests.enumerated()).reversed(), id: \.element.id) { offset, test in
                    if offset >= index && offset <= index + 1 {
                        SwipeCard(test: test)
                            .scaleEffect(offset == index ? 1 : 0.92, anchor: .top)
                            .offset(y: offset == index ? 0 : -Theme.Spacing.xs - 2)
                            .offset(offset == index ? drag : .zero)
                            .rotationEffect(.degrees(offset == index && !reduceMotion ? Double(drag.width / 24) : 0))
                            .overlay(alignment: .top) { if offset == index { stamp } }
                            .gesture(offset == index ? dragGesture : nil)
                            .transition(.identity)
                    }
                }
            }
            .frame(maxWidth: Theme.Size.swipeCard)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .layoutPriority(1)
            HStack(spacing: Theme.Spacing.section + Theme.Spacing.xs) {
                thumb(liked: false)
                thumb(liked: true)
            }
            .padding(.top, Theme.Spacing.xs)
            Spacer(minLength: Theme.Spacing.md)
            if let dots {
                ProgressDots(count: dots.count, current: dots.current)
                    .padding(.bottom, Theme.Spacing.lg)
            }
        }
        .padding(.top, Theme.Spacing.lg)
        .dynamicTypeSize(...Theme.Size.fixedPageType)
        .background(alignment: .bottom) { CloudFooter() }
        .sensoryFeedback(.selection, trigger: decided)
        .sensoryFeedback(.impact(weight: .light), trigger: pastThreshold) { _, new in new }
    }

    @ViewBuilder
    private var stamp: some View {
        if abs(drag.width) > 24 {
            Image(systemName: drag.width > 0 ? "hand.thumbsup.fill" : "hand.thumbsdown.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(drag.width > 0 ? Theme.success : Theme.danger)
                .padding(Theme.Spacing.md)
                .background(Theme.card, in: .circle)
                .opacity(min(1, abs(drag.width) / threshold))
                .padding(.top, Theme.Spacing.lg)
                .accessibilityHidden(true)
        }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                drag = value.translation
                pastThreshold = abs(value.translation.width) > threshold
            }
            .onEnded { value in
                if abs(value.translation.width) > threshold {
                    decide(liked: value.translation.width > 0)
                } else {
                    withAnimation(Motion.card) { drag = .zero }
                }
            }
    }

    private func thumb(liked: Bool) -> some View {
        Button { decide(liked: liked) } label: {
            Image(systemName: liked ? "hand.thumbsup.fill" : "hand.thumbsdown.fill")
                .font(.system(.title2, weight: .semibold))
                .foregroundStyle(liked ? Theme.success : Theme.accent)
                .frame(width: Theme.Size.thumbButton, height: Theme.Size.thumbButton)
                .background(Theme.card.shadow(Theme.Shadow.card), in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(liked ? "Interested" : "Not for me")
        .disabled(index >= tests.count)
    }

    private func decide(liked: Bool) {
        guard index < tests.count else { return }
        let test = tests[index]
        if liked && !model.likedTests.contains(test.id) { model.likedTests.append(test.id) }
        decided += 1
        let exit = CGSize(width: liked ? 600 : -600, height: drag.height)
        withAnimation(Motion.respecting(reduceMotion, Motion.card)) {
            drag = reduceMotion ? .zero : exit
        } completion: {
            drag = .zero
            pastThreshold = false
            if index + 1 >= tests.count {
                next()
            } else {
                index += 1
            }
        }
    }
}
