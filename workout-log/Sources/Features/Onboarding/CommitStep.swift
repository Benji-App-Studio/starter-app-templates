import SwiftUI

/// "I will use Setlog to…": hold Kip until the ring fills. The label moves from the hint to
/// "Keep holding" to "Almost there…"; letting go early drains the ring. A full hold commits with a
/// success haptic and moves on by itself. VoiceOver gets a Commit action instead of the hold.
struct CommitStep: View {
    @Environment(AppModel.self) private var model
    let onDone: () -> Void
    @State private var pressing = false
    @State private var progress = 0.0
    @State private var almost = false
    @State private var done = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.sm) {
                    Text(OnboardingConfig.commitTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(OnboardingConfig.commitLine(model.profile.goal))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                ring
                Text(label)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(done ? Theme.success : Theme.accent)
                    .contentTransition(.opacity)
                    .animation(Motion.quick, value: label)
            }
            .padding(Theme.Spacing.gutter)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollIndicators(.hidden)
        .sensoryFeedback(.impact(weight: .light), trigger: pressing) { _, new in new && !done }
        .sensoryFeedback(.success, trigger: done)
        .task(id: pressing) { await follow(pressing) }
    }

    private var label: String {
        if done { return OnboardingConfig.commitDone }
        if almost { return OnboardingConfig.commitAlmost }
        return pressing ? OnboardingConfig.commitHolding : OnboardingConfig.commitIdle
    }

    private var ring: some View {
        ZStack {
            Circle()
                .fill(done ? Theme.successTint : Theme.surface)
            Circle()
                .stroke(Theme.track, lineWidth: Theme.Size.commitStroke)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(done ? Theme.success : Theme.accent,
                        style: StrokeStyle(lineWidth: Theme.Size.commitStroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Mascot(pose: done ? .cheer : .face, size: Theme.Size.mascotMedium)
        }
        .padding(Theme.Size.commitStroke / 2)
        .frame(width: Theme.Size.commitRing, height: Theme.Size.commitRing)
        .contentShape(.circle)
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

    private func follow(_ isPressing: Bool) async {
        guard !done else { return }
        if isPressing {
            withAnimation(.linear(duration: Motion.commitHold)) { progress = 1 }
            do {
                try await Task.sleep(for: .seconds(Motion.commitHold * Motion.commitAlmost))
            } catch {
                return
            }
            almost = true
        } else {
            almost = false
            withAnimation(Motion.quick) { progress = 0 }
        }
    }

    private func complete() {
        guard !done else { return }
        done = true
        withAnimation(Motion.quick) { progress = 1 }
        Task {
            try? await Task.sleep(for: Motion.commitSettle)
            onDone()
        }
    }
}
