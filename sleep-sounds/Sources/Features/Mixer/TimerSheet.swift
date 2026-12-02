import SwiftUI

/// The sleep-timer sheet: a dial to drag, quick picks under it, one button to set it.
struct TimerSheet: View {
    let target: TimerTarget
    @State private var minutes: Int?
    @State private var confirmed = false

    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let quickPicks: [Int?] = [nil, 15, 30, 45, 60, 90]
    /// Three picks a row; two at the largest text sizes so "90 min" stays whole.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: dynamicTypeSize.isAccessibilitySize ? 2 : 3)
    }

    init(target: TimerTarget, initialMinutes: Int?) {
        self.target = target
        _minutes = State(initialValue: initialMinutes)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(target == .tonight ? "Sleep timer" : "Default sleep timer")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(target == .tonight
                         ? "The mix fades out and stops when the time is up."
                         : "Every mix starts with this timer. You can still change it for the night.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }

                TimerDial(minutes: $minutes)
                    .frame(maxWidth: .infinity)

                LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                    ForEach(Self.quickPicks, id: \.self) { pick in
                        QuickPick(minutes: pick, isSelected: pick == minutes) { minutes = pick }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: buttonTitle, action: apply)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationBackground(Theme.surface)
        .sensoryFeedback(.success, trigger: confirmed)
    }

    private var buttonTitle: String {
        minutes.map { "Fade out after \($0) minutes" } ?? "Play until I stop it"
    }

    private func apply() {
        switch target {
        case .tonight: mixer.setTimer(minutes)
        case .standard: model.timerMinutes = minutes
        }
        confirmed = true
        dismiss()
    }
}
