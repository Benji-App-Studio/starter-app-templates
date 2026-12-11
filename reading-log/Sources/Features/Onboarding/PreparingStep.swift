import SwiftUI

/// "We're preparing the app for you": three lines tick off in turn, then the plan opens.
struct PreparingStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var done = 0
    @State private var finished = false

    private let lines = OnboardingConfig.preparingLines

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Mascot(pose: .desk, size: Theme.Size.heroArt, breathes: true)
            Text(model.name.isEmpty ? "We're preparing the app for you" : "\(model.name), we're preparing the app for you")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    HStack(spacing: Theme.Spacing.sm) {
                        CheckMark(isOn: index < done)
                        Text(line)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(index < done ? Theme.ink : Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .opacity(index <= done ? 1 : 0.5)
                    .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: done)
                }
            }
            Spacer()
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity)
        .sensoryFeedback(.success, trigger: finished) { _, new in new }
        .task {
            for index in lines.indices {
                try? await Task.sleep(for: .seconds(Motion.loaderLine))
                done = index + 1
            }
            finished = true
            try? await Task.sleep(for: .seconds(Motion.loaderLine / 2))
            if !Task.isCancelled { onNext() }
        }
    }
}
