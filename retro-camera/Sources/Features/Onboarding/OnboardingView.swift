import SwiftUI

/// Seven steps over full-bleed photos. The back chevron, the button and the progress dashes under
/// it never move; the picture and the words change in place. The last three steps have two
/// states: first "Try" (outlined), then the result and "Continue" (filled).
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @State private var step = OnboardingStep.simple
    @State private var tried: Set<OnboardingStep> = []
    @State private var isPeeking = false
    @State private var windsForward = true
    @State private var turnsPage = false

    private var isTried: Bool { tried.contains(step) }
    private var needsTry: Bool { step.tryLabel != nil && !isTried }
    private var isLast: Bool { step == OnboardingStep.allCases.last }

    private var buttonTitle: String {
        if needsTry { return step.tryLabel ?? "Continue" }
        return isLast ? "Get started" : "Continue"
    }

    var body: some View {
        ZStack {
            page
                .id(step)
                .transition(FilmAdvance())
        }
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .background(Theme.Darkroom.background)
        .animation(Motion.advance, value: step)
        .animation(Motion.step, value: isTried)
        .environment(\.windsForward, windsForward)
        .environment(\.turnsPage, turnsPage)
        .task(id: step) { await SamplePicture.prepare(step.pictures + nextPictures) }
        .sensoryFeedback(.selection, trigger: step)
        .sensoryFeedback(.success, trigger: tried.count)
    }

    /// The picture and the words, one frame of the film.
    private var page: some View {
        VStack(spacing: 0) {
            OnboardingArt(step: step, isTried: isTried, isPeeking: isPeeking)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
                .onLongPressGesture(minimumDuration: 0.12, perform: {}, onPressingChanged: { pressing in
                    isPeeking = pressing && isTried
                })
            words
        }
        .background {
            OnboardingBackdrop(step: step, isTried: isTried, isPeeking: isPeeking)
                .ignoresSafeArea()
        }
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.md) {
            PrimaryButton(title: buttonTitle, style: needsTry ? .outline : .accent, action: advance)
                .padding(.horizontal, Theme.Spacing.gutter)
                .environment(\.turnsPage, false)
            dashes
        }
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xs)
    }

    private var header: some View {
        HStack {
            GlyphButton(title: "Back", symbol: "chevron.left", tint: Theme.Darkroom.paper,
                        disc: .black.opacity(0.3), action: back)
            .opacity(step == .simple ? 0 : 1)
            .disabled(step == .simple)
            .accessibilityHidden(step == .simple)
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.discGutter)
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(isTried ? (step.triedTitle ?? step.title) : step.title)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.Darkroom.paper)
                .accessibilityAddTraits(.isHeader)
            Text(isTried ? (step.triedBody ?? step.line) : step.line)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.Darkroom.paper.opacity(0.82))
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .id(isTried)
        .transition(Uncovered())
        .frame(maxWidth: 520)
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var dashes: some View {
        HStack(spacing: 6) {
            ForEach(OnboardingStep.allCases) { item in
                Capsule()
                    .fill(Theme.Darkroom.paper.opacity(item == step ? 1 : 0.3))
                    .frame(width: item == step ? 28 : 18, height: 3)
            }
        }
        .frame(height: Theme.Spacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(step.rawValue + 1) of \(OnboardingStep.allCases.count)")
    }

    /// Made while this step is on screen, so the next page is complete when it is wound in.
    private var nextPictures: [SamplePicture] {
        OnboardingStep(rawValue: step.rawValue + 1)?.pictures ?? PaywallStep.allCases.flatMap(\.pictures)
    }

    private func advance() {
        if needsTry {
            turnsPage = false
            tried.insert(step)
            return
        }
        isPeeking = false
        if let next = OnboardingStep(rawValue: step.rawValue + 1) {
            turnsPage = true
            windsForward = true
            step = next
        } else {
            model.onboardingDone = true
        }
    }

    private func back() {
        isPeeking = false
        if let previous = OnboardingStep(rawValue: step.rawValue - 1) {
            turnsPage = true
            windsForward = false
            step = previous
        }
    }
}
