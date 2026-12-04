import SwiftUI

/// The first screen: a carousel that turns by itself, then GET STARTED.
struct IntroStepView: View {
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(HydrationSettings.self) private var settings
    @State private var page: Int? = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text(AppConfig.name)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.accentInk)
                .padding(.top, Theme.Spacing.md)
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(IntroPage.all) { item in
                        VStack(spacing: Theme.Spacing.lg) {
                            Image(item.image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: Theme.Size.onboardingCharacter)
                                .accessibilityHidden(true)
                            Text(item.title)
                                .font(Theme.Typeface.display)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(Theme.Scale.hero)
                                .layoutPriority(1)
                            Text(item.text)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.secondary)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(Theme.Scale.line)
                        }
                        .padding(.horizontal, Theme.Spacing.section)
                        .containerRelativeFrame(.horizontal)
                        .id(item.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(IntroPage.all) { item in
                    Capsule()
                        .fill(item.id == page ? Theme.accent : Theme.muted)
                        .frame(width: item.id == page ? 22 : 8, height: 8)
                }
            }
            .animation(Motion.quick, value: page)
            .accessibilityHidden(true)
            PillButton(title: "GET STARTED", expands: true, action: onNext)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .task {
            guard !reduceMotion, settings.animations else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.introHold)
                withAnimation(Motion.step) { page = ((page ?? 0) + 1) % IntroPage.all.count }
            }
        }
    }
}
