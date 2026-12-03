import SwiftUI

/// "Select a duration for your mix": hour and minute wheels, Save, or play all night.
struct DurationSheet: View {
    let target: TimerTarget
    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var hours: Int
    @State private var minutes: Int
    @State private var confirmed = false

    init(target: TimerTarget, initialMinutes: Int?) {
        self.target = target
        let total = initialMinutes ?? 45
        _hours = State(initialValue: min(9, total / 60))
        _minutes = State(initialValue: (total % 60) / 5 * 5)
    }

    private var total: Int { hours * 60 + minutes }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text(target == .tonight ? "Select a duration for your mix" : "Default sleep timer")
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text("The mix fades out over \(NightFormat.fade(model.fadeSeconds)) at the end, then stops.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            HStack(spacing: 0) {
                Picker("Hours", selection: $hours) {
                    ForEach(0..<10, id: \.self) { Text("\($0) h").tag($0) }
                }
                Picker("Minutes", selection: $minutes) {
                    ForEach(Array(stride(from: 0, to: 60, by: 5)), id: \.self) { Text("\($0) min").tag($0) }
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            Spacer(minLength: 0)
            PrimaryButton(title: "Save", isEnabled: total > 0) { apply(total) }
            Button("Play all night") { apply(nil) }
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xs)
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationBackground(Theme.surface)
        .sensoryFeedback(.success, trigger: confirmed)
    }

    private func apply(_ minutes: Int?) {
        switch target {
        case .tonight: mixer.setTimer(minutes)
        case .standard: model.timerMinutes = minutes
        }
        confirmed = true
        dismiss()
    }
}
