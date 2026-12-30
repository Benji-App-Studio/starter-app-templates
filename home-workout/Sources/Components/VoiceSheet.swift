import SwiftUI

/// How much the partner says and how loud. The same sheet opens from the player, a workout's page
/// and Settings. Outside a workout it plays a sample; during one, you hear the change in the workout.
struct VoiceSheet: View {
    var isInWorkout = false
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var sample: Coach?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    GroupedRows {
                        ForEach(CoachLevel.allCases) { level in
                            row(level)
                        }
                    }
                    if model.coachLevel != .off {
                        volume($model.coachVolume)
                    }
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.step, value: model.coachLevel)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .navigationTitle(isInWorkout ? "Voice" : "\(model.partner.name)'s voice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .sensoryFeedback(.selection, trigger: model.coachLevel)
        .onDisappear { sample?.stop() }
    }

    private func row(_ level: CoachLevel) -> some View {
        let isChosen = level == model.coachLevel
        return Button {
            model.coachLevel = level
            playSample()
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(level.detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "checkmark")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .opacity(isChosen ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private func volume(_ value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Voice volume")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityHidden(true)
            Slider(value: value, in: 0.1...1) {
                Text("Voice volume")
            } minimumValueLabel: {
                Image(systemName: "speaker.fill")
            } maximumValueLabel: {
                Image(systemName: "speaker.wave.3.fill")
            } onEditingChanged: { isMoving in
                if !isMoving { playSample() }
            }
            .tint(Theme.accent)
            .foregroundStyle(Theme.secondary)
            Text("Your music gets quieter while \(model.partner.name) talks.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func playSample() {
        guard !isInWorkout else { return }
        sample?.stop()
        let coach = Coach(partner: model.partner, level: model.coachLevel, volume: model.coachVolume)
        sample = coach
        coach.say([.hello(model.partner)], [.count(3), .count(2), .count(1), .go])
    }
}
