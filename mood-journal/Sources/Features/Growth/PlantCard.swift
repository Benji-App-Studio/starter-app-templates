import SwiftUI

/// Pip and the plant that grows with every active day. When a new stage was reached since the last
/// visit, the old picture shows first and then grows into the new one.
struct PlantCard: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let stage: PlantStage
    @State private var shown: Int?
    @State private var grew = false

    var body: some View {
        let picture = shown ?? stage.index
        VStack(spacing: Theme.Spacing.md) {
            ZStack {
                Image(PlantStage.image(picture))
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.plant)
                    .id(picture)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.94, anchor: .bottom)))
            }
            // The small plants leave the top of the picture empty, so the card starts lower for them.
            .frame(height: picture < PlantStage.firstTall ? Theme.Size.plantLow : Theme.Size.plant, alignment: .bottom)
            .clipped()
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xxs) {
                Text(grew ? GrowthConfig.grew : stage.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                Text(stage.line)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            VStack(spacing: Theme.Spacing.xs) {
                ProgressTrack(value: stage.progress, tint: Theme.success, track: Theme.fill)
                    .accessibilityHidden(true)
                HStack(alignment: .firstTextBaseline) {
                    Text(stage.activeDays == 1 ? "1 active day" : "\(stage.activeDays) active days")
                        .foregroundStyle(Theme.ink)
                        .fontWeight(.semibold)
                    Spacer(minLength: Theme.Spacing.xs)
                    if let days = stage.daysToNext {
                        Text(days == 1 ? "1 more day to grow" : "\(days) more days to grow")
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .font(Theme.Typeface.caption)
                .monospacedDigit()
            }
            Text(GrowthConfig.missedDay)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .combine)
        .sensoryFeedback(.success, trigger: grew) { _, new in new }
        .task(id: stage.index) { await grow() }
    }

    private func grow() async {
        let seen = min(model.plantStage, stage.index)
        model.plantStage = stage.index
        shown = seen
        guard seen < stage.index else { return }
        try? await Task.sleep(for: .milliseconds(600))
        withAnimation(Motion.respecting(reduceMotion, Motion.celebrate)) {
            shown = stage.index
            grew = true
        }
        try? await Task.sleep(for: Motion.toastHold)
        withAnimation(Motion.quick) { grew = false }
    }
}
