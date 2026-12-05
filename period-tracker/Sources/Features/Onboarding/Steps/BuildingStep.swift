import SwiftUI

/// "Building your plan": four stages, each with a headline and a picture, while the bar fills
/// 30, 47, 76 and 100 percent, as in the reference. Moves on by itself.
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
            ZStack {
                Circle()
                    .stroke(Theme.track, lineWidth: Theme.Stroke.bigRing)
                Circle()
                    .trim(from: 0, to: Double(stages[stage].percent) / 100)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.bigRing, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Mascot(pose: stages[stage].pose, size: Theme.Size.stepArt)
                    .id(stage)
                    .transition(.opacity)
            }
            .frame(width: Theme.Size.heroArt + 40, height: Theme.Size.heroArt + 40)
            Text(stages[stage].title)
                .font(Theme.Typeface.title)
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
            HStack(spacing: Theme.Spacing.sm) {
                ProgressBar(value: Double(stages[stage].percent) / 100, height: 10)
                Text("\(stages[stage].percent)%")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(stages[stage].percent)))
                    .frame(minWidth: 48, alignment: .trailing)
            }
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
