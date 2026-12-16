import SwiftUI

/// "Building your plan": four stages, each with a big Posy and a headline, while a wide bar with
/// its percentage inside the fill reaches 30, 47, 76 and 100 percent, as in the reference. Moves on by itself.
struct BuildingStep: View {
    let onDone: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage = 0

    private let stages: [(title: String, pose: MascotPose, percent: Int)] = [
        ("Accurate period and ovulation predictions", .calendar, 30),
        ("Daily insights and PMS relief", .read, 47),
        ("Cycle analysis for your health", .think, 76),
        ("100% private", .shield, 100),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.section)
            Mascot(pose: stages[stage].pose, size: Theme.Size.sceneArt)
                .id(stage)
                .transition(.opacity)
                .frame(maxWidth: .infinity)
                .background(Theme.violetSoft.opacity(0.6), in: .circle)
            Text(stages[stage].title)
                .font(Theme.Typeface.stepTitle)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .id("title-\(stage)")
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            if stage == stages.count - 1 {
                Label("Your body. Your data. Kept on this phone.", systemImage: "lock.fill")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .transition(.opacity)
            }
            Spacer(minLength: Theme.Spacing.section)
            PercentBar(percent: stages[stage].percent)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xl)
        .animation(Motion.value, value: stage)
        .task {
            for next in 1..<stages.count {
                try? await Task.sleep(for: Motion.loaderStage)
                stage = next
            }
            try? await Task.sleep(for: Motion.loaderStage)
            onDone()
        }
    }
}
