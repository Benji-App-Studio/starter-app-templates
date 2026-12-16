import SwiftUI

/// Step 4: a three-stop slider. The partner's pose and the notes change with it, and the level sets
/// work and rest lengths.
struct LevelStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sliderValue: Double = 1
    @ScaledMetric(relativeTo: .callout) private var checkWidth: CGFloat = 24

    var body: some View {
        StepScroll(title: "How fit are you right now?") {
            VStack(spacing: Theme.Spacing.sm) {
                PartnerArt(partner: model.partner, pose: model.level.pose, stage: false)
                    .artHeight(200)
                    .frame(maxWidth: .infinity)
                    .id(model.level)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.96)))
                Text(model.level.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
            }
            Slider(value: $sliderValue, in: 0...2, step: 1) {
                Text("Fitness level")
            }
            .accessibilityValue(model.level.title)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(model.level.points + [timingNote], id: \.self) { point in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.done)
                            .frame(width: checkWidth)
                            .accessibilityHidden(true)
                        Text(point)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(Theme.Typeface.callout)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 120, alignment: .top)
        }
        .onAppear { sliderValue = Double(model.level.rawValue) }
        .onChange(of: sliderValue) { _, value in
            model.level = FitnessLevel(rawValue: Int(value.rounded())) ?? .intermediate
        }
        .animation(Motion.step, value: model.level)
        .sensoryFeedback(.selection, trigger: model.level)
    }

    private var timingNote: String {
        "\(model.level.workSeconds) seconds per move, \(model.level.restSeconds) seconds rest."
    }
}
