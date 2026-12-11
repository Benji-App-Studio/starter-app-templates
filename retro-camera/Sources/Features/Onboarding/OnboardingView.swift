import SwiftUI

/// Seven steps with a fixed header (progress dashes) and a fixed button; only the middle changes.
/// The last three steps have two states: first "Try", then the result and "Continue".
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var step = OnboardingStep.simple
    @State private var tried: Set<OnboardingStep> = []
    @State private var scroll = ScrollPosition(edge: .top)

    private var isTried: Bool { tried.contains(step) }
    private var needsTry: Bool { step.tryLabel != nil && !isTried }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    OnboardingArt(step: step, isTried: isTried)
                        .frame(maxWidth: .infinity)
                        .frame(height: 380)
                        // The art is a fixed-size picture: its small labels stop growing here so
                        // film names stay whole at the largest text sizes.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(isTried ? (step.triedTitle ?? step.title) : step.title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .contentTransition(.opacity)
                        Text(isTried ? (step.triedBody ?? step.line) : step.line)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .contentTransition(.opacity)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .scrollPosition($scroll)
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: step) { scroll.scrollTo(edge: .top) }
            .animation(Motion.step, value: step)
            .animation(Motion.step, value: isTried)

            PrimaryButton(title: needsTry ? (step.tryLabel ?? "Continue") : "Continue", action: advance)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: step)
        .sensoryFeedback(.success, trigger: tried.count)
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: back)
                .labelStyle(.iconOnly)
                .font(.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .opacity(step == .simple ? 0 : 1)
                .disabled(step == .simple)
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(OnboardingStep.allCases) { item in
                    Capsule()
                        .fill(item.rawValue <= step.rawValue ? Theme.accent : Theme.raised)
                        .frame(height: 4)
                }
            }
            .animation(Motion.step, value: step)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Step \(step.rawValue + 1) of \(OnboardingStep.allCases.count)")
            Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private func advance() {
        if needsTry {
            tried.insert(step)
            return
        }
        if let next = OnboardingStep(rawValue: step.rawValue + 1) {
            step = next
        } else {
            model.onboardingDone = true
        }
    }

    private func back() {
        if let previous = OnboardingStep(rawValue: step.rawValue - 1) {
            step = previous
        }
    }
}
