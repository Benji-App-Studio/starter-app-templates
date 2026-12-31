import SwiftUI

/// "I will use Setlog to…": hold Kip and the plates slide onto his bar. The label moves from the hint
/// to "Keep holding" to "Almost there…"; letting go early takes the plates off again. A full hold
/// commits: Kip has the bar over his head, and the page moves on by itself. VoiceOver gets a Commit
/// action instead of the hold.
struct CommitStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    @State private var pressing = false
    @State private var load = 0.0
    @State private var plates = 0
    @State private var almost = false
    @State private var done = false

    var body: some View {
        FilledPage {
            VStack(spacing: Theme.Spacing.sm) {
                Text(OnboardingConfig.commitTitle)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .racked()
                Text(OnboardingConfig.commitLine(model.profile.goal))
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .racked(1)
            }
            .multilineTextAlignment(.center)
        } content: {
            VStack(spacing: Theme.Spacing.xl) {
                lifter
                    .racked(2)
                Text(label)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(done ? Theme.success : Theme.accent)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.numericText())
                    .animation(Motion.step, value: label)
                    .racked(3)
            }
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: plates) { old, new in new > old }
        .sensoryFeedback(.success, trigger: done)
        .task(id: pressing) { await follow(pressing) }
    }

    private var label: String {
        if done { return OnboardingConfig.commitDone }
        if almost { return OnboardingConfig.commitAlmost }
        return pressing ? OnboardingConfig.commitHolding : OnboardingConfig.commitIdle
    }

    /// Kip behind the bar on the floor; when it is loaded he takes it up.
    private var lifter: some View {
        ZStack(alignment: .bottom) {
            Mascot(pose: done ? .lift : .flex, size: done ? Theme.Size.mascotLifting : Theme.Size.mascotHero)
                .offset(y: done || reduceMotion ? 0 : -Theme.Spacing.xl)
            if !done {
                LoadedBar(load: load)
                    .frame(height: Theme.Size.commitBar)
                    .transition(.identity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Theme.Size.mascotHero + Theme.Spacing.section, alignment: .bottom)
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: Motion.commitHold, maximumDistance: Theme.Size.tapTarget) {
            complete()
        } onPressingChanged: { isPressing in
            pressing = isPressing
        }
        .accessibilityElement()
        .accessibilityLabel(OnboardingConfig.commitIdle)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: OnboardingConfig.commitAction) { complete() }
        .accessibilityAction { complete() }
    }

    /// Loads the bar while the finger is down, with a thud for each pair of plates.
    private func follow(_ isPressing: Bool) async {
        guard !done else { return }
        guard isPressing else {
            almost = false
            plates = 0
            withAnimation(Motion.fill) { load = 0 }
            return
        }
        withAnimation(.linear(duration: Motion.commitHold)) { load = 1 }
        for pair in 1...3 {
            do {
                try await Task.sleep(for: .seconds(Motion.commitHold / 4))
            } catch {
                return
            }
            plates = pair
            almost = pair == 3
        }
    }

    private func complete() {
        guard !done else { return }
        withAnimation(Motion.reduced(Motion.step, reduceMotion: reduceMotion)) { done = true }
        Task {
            try? await Task.sleep(for: Motion.commitSettle)
            onDone()
        }
    }
}
