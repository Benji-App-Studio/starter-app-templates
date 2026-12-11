import SwiftUI

/// Step 14: the plan loader. A percent climbs while each line fills and ticks, then it moves on.
struct BuildingStep: View {
    let onDone: () -> Void

    @State private var percent = 0
    private let lines = OnboardingConfig.buildingLines

    private var completedLines: Int {
        min(lines.count, percent * lines.count / 100)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            ZStack {
                Circle()
                    .stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                Circle()
                    .trim(from: 0, to: CGFloat(percent) / 100)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .motion(Motion.quick, value: percent)
                Text("\(percent)%")
                    .font(Theme.Typeface.counter.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(percent)))
                    .motion(Motion.quick, value: percent)
            }
            .frame(width: Theme.Size.heroArt * 0.8, height: Theme.Size.heroArt * 0.8)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Building your plan, \(percent) percent")
            Text("Building your plan")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    let done = index < completedLines
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: done ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(done ? Theme.positive : Theme.faint)
                            .contentTransition(.symbolEffect(.replace))
                            .accessibilityHidden(true)
                        Text(line)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(done ? Theme.ink : Theme.muted)
                    }
                    .motion(Motion.quick, value: done)
                }
            }
            .card()
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .sensoryFeedback(.impact(weight: .light), trigger: completedLines)
        .sensoryFeedback(.success, trigger: percent == 100)
        .task { await run() }
    }

    private func run() async {
        let total = Motion.loaderLine * Double(lines.count)
        let step = Duration.seconds(total / 100)
        while percent < 100 {
            try? await Task.sleep(for: step)
            if Task.isCancelled { return }
            percent += 1
        }
        try? await Task.sleep(for: .milliseconds(600))
        if !Task.isCancelled { onDone() }
    }
}
