import SwiftUI

/// Four slides over dark desk illustrations. Swipe or tap Continue; the last one opens the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    private var slides: [OnboardingSlide] { OnboardingConfig.slides }
    private var isLast: Bool { index == slides.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $index) {
                ForEach(Array(slides.enumerated()), id: \.element.id) { offset, slide in
                    OnboardingSlideView(slide: slide)
                        .tag(offset)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .top)
            VStack(spacing: Theme.Spacing.lg) {
                dots
                PrimaryButton(title: isLast ? "Get started" : "Continue") {
                    if isLast {
                        model.onboardingDone = true
                    } else {
                        withAnimation(reduceMotion ? nil : Motion.step) { index += 1 }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .background(Theme.night.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(.selection, trigger: index)
    }

    private var dots: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(slides.indices, id: \.self) { offset in
                Capsule()
                    .fill(offset == index ? Theme.accent : Color.white.opacity(0.3))
                    .frame(width: offset == index ? 22 : 8, height: 8)
            }
        }
        .animation(reduceMotion ? nil : Motion.quick, value: index)
        .accessibilityElement()
        .accessibilityLabel("Step \(index + 1) of \(slides.count)")
    }
}
