import SwiftUI

/// Step 4: a three-stop slider. The partner's pose and the notes change with it, and the level sets
/// work and rest lengths.
struct LevelStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sliderValue: Double = 1

    var body: some View {
        StepScroll {
            StepTitle(title: "How fit are you right now?", subtitle: "Be honest. Rally sets your work and rest times from this.")
            PartnerArt(partner: model.partner, pose: model.level.pose)
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .id(model.level)
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.96)))
            VStack(spacing: Theme.Spacing.sm) {
                Text(model.level.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.opacity)
                Slider(value: $sliderValue, in: 0...2, step: 1) {
                    Text("Fitness level")
                } minimumValueLabel: {
                    Image(systemName: "tortoise").foregroundStyle(Theme.muted).accessibilityHidden(true)
                } maximumValueLabel: {
                    Image(systemName: "hare").foregroundStyle(Theme.muted).accessibilityHidden(true)
                }
                .accessibilityValue(model.level.title)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(model.level.points + [timingNote], id: \.self) { point in
                    Label {
                        Text(point).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                    }
                    .font(Theme.Typeface.callout)
                }
            }
            .card()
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
