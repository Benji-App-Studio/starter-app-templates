import SwiftUI

/// One screen, five steps in place: welcome, artwork, palettes, brushes, then the preparing page.
/// The progress bars and the Continue button never move; only the middle changes. The questions
/// are multi-select and Continue stays disabled until at least one option is picked.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = Step.welcome
    @State private var art: Set<String> = []
    @State private var palettes: Set<String> = []
    @State private var brushes: Set<String> = []

    private enum Step: Int, CaseIterable {
        case welcome, art, palettes, brushes, loader
    }

    private var canContinue: Bool {
        switch step {
        case .welcome, .loader: true
        case .art: !art.isEmpty
        case .palettes: !palettes.isEmpty
        case .brushes: !brushes.isEmpty
        }
    }

    /// Changes with any pick, for the selection tick.
    private var pickCount: Int { art.count + palettes.count + brushes.count }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if step == .loader {
                LoaderStep(onFinished: finish)
                    .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    SegmentProgress(current: step == .welcome ? nil : step.rawValue - 1)
                        .opacity(step == .welcome ? 0 : 1)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.lg)

                    Group {
                        switch step {
                        case .welcome:
                            WelcomeStep()
                        case .art:
                            question(OnboardingConfig.artTitle) { ArtStep(picked: $art) }
                        case .palettes:
                            question(OnboardingConfig.paletteTitle) { PaletteStep(picked: $palettes) }
                        case .brushes:
                            question(OnboardingConfig.brushTitle) { BrushStep(picked: $brushes) }
                        case .loader:
                            EmptyView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))

                    PillButton(title: "Continue", isEnabled: canContinue, expands: false, action: next)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.sm)
                        .padding(.bottom, Theme.Spacing.md)
                        .background(Theme.background)
                }
                .transition(.opacity)
            }
        }
        // The paper fades in over the very top so the clock stays readable on the welcome art.
        .overlay(alignment: .top) {
            if step == .welcome { TopFade().transition(.opacity) }
        }
        .animation(Motion.step, value: step)
        .sensoryFeedback(.selection, trigger: pickCount)
    }

    private func question(_ title: String, @ViewBuilder options: () -> some View) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                options()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
    }

    private func next() {
        guard let following = Step(rawValue: step.rawValue + 1) else { return }
        if following == .loader { store() }
        step = following
    }

    /// Answers are kept in the order the questions list their options.
    private func store() {
        model.answers[OnboardingConfig.artQuestionID] = OnboardingConfig.artOptions.filter(art.contains).joined(separator: ",")
        model.answers[OnboardingConfig.paletteQuestionID] = OnboardingConfig.paletteOptions.filter(palettes.contains).joined(separator: ",")
        model.answers[OnboardingConfig.brushQuestionID] = OnboardingConfig.brushOptions.map(\.rawValue).filter(brushes.contains).joined(separator: ",")
    }

    private func finish() {
        model.applyOnboardingAnswers()
        model.onboardingDone = true
    }
}
