import SwiftUI

/// The reference's six steps: four feature slides, "What instrument are you tuning?", then
/// microphone access with the system prompt. Finishing hands over to the paywall pages.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var instrumentID = InstrumentLibrary.guitar.id
    @State private var isAsking = false

    private let slides = OnboardingConfig.slides
    private var instrumentPage: Int { slides.count }
    private var microphonePage: Int { slides.count + 1 }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ZStack {
                Group {
                    if page < slides.count {
                        slideView(slides[page])
                    } else if page == instrumentPage {
                        instrumentView
                    } else {
                        microphoneView
                    }
                }
                .id(page)
                .transition(Motion.pageTransition(reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity, alignment: .top)
            footer
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: page)
        .sensoryFeedback(.selection, trigger: instrumentID)
        .sensoryFeedback(.impact(weight: .light), trigger: page)
        .onAppear { instrumentID = model.instrumentID }
    }

    // MARK: Pages

    private var topBar: some View {
        HStack {
            if page > 0 {
                Button { page -= 1 } label: {
                    Image(systemName: "chevron.left")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Back")
                .accessibilityIdentifier("onboarding-back")
            }
            Spacer()
        }
        .frame(height: Theme.Size.tapTarget)
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private func slideView(_ slide: OnboardingSlide) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                SlideArt(art: slide.id)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("\(Text(slide.title).foregroundStyle(Theme.ink))\n\(Text(slide.highlight).foregroundStyle(Theme.accent))")
                        .font(Theme.Typeface.display)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(slide.subtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var instrumentView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(OnboardingConfig.instrumentTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(OnboardingConfig.instrumentSubtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)],
                          spacing: Theme.Spacing.sm) {
                    ForEach(InstrumentLibrary.all) { instrument in
                        InstrumentTile(instrument: instrument, isSelected: instrumentID == instrument.id) {
                            instrumentID = instrument.id
                        }
                    }
                }
                .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: instrumentID)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var microphoneView: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Image(systemName: "mic.fill")
                    .font(.system(size: Theme.Size.badge * 0.5, weight: .semibold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.badge * 1.4, height: Theme.Size.badge * 1.4)
                    .background(Theme.accent, in: .circle)
                    .neonGlow(Theme.accent, radius: Theme.glowRadius * 2)
                    .symbolEffect(.pulse, isActive: !reduceMotion)
                    .padding(.top, Theme.Spacing.section)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.sm) {
                    Text(OnboardingConfig.microphoneTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(OnboardingConfig.microphoneSubtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.md) {
            if page < slides.count {
                PageDots(count: slides.count, current: page)
            }
            PrimaryButton(title: page == microphonePage ? "Allow microphone" : "Continue", isLoading: isAsking, action: advance)
                .accessibilityIdentifier("onboarding-continue")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    // MARK: Actions

    private func advance() {
        switch page {
        case ..<instrumentPage:
            page += 1
        case instrumentPage:
            model.select(InstrumentLibrary.instrument(id: instrumentID))
            page += 1
        default:
            isAsking = true
            Task {
                _ = await MicrophoneInput.requestPermission()
                isAsking = false
                model.onboardingDone = true
            }
        }
    }
}
