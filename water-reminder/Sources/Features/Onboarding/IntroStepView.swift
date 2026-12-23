import SwiftUI

/// The first screen: a carousel that turns by itself (an icon, a heading, a character), confetti on
/// the last page, and GET STARTED.
struct IntroStepView: View {
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(HydrationSettings.self) private var settings
    @State private var page: Int? = 0
    @State private var confetti = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(IntroPage.all) { item in
                        pageView(item)
                            .containerRelativeFrame(.horizontal)
                            .id(item.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            PillButton(title: "GET STARTED", action: onNext)
                .frame(minWidth: Theme.Size.pillWidth)
                .padding(.bottom, Theme.Spacing.section + Theme.Spacing.xs)
        }
        .overlay { ConfettiBurst(trigger: confetti, enabled: settings.animations).ignoresSafeArea() }
        .onChange(of: page) { _, new in
            if new == IntroPage.all.count - 1 { confetti += 1 }
        }
        .task {
            guard !reduceMotion, settings.animations else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.introHold)
                withAnimation(Motion.step) { page = ((page ?? 0) + 1) % IntroPage.all.count }
            }
        }
    }

    private func pageView(_ item: IntroPage) -> some View {
        VStack(spacing: Theme.Spacing.xl) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(decorative: item.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.introIcon, height: Theme.Size.introIcon)
                    .accessibilityHidden(true)
                Text(item.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(Theme.Scale.hero)
            }
            .padding(.top, Theme.Spacing.section)
            Image(decorative: item.image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.onboardingCharacter, maxHeight: .infinity)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.section)
    }
}
