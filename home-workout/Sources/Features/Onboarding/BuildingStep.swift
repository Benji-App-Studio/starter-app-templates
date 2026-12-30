import SwiftUI

/// Step 12: a short "building your plan" moment. A ring fills around the calendar badge while the
/// lines below tick off what the answers changed, then the step moves on by itself.
struct BuildingStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var done = 0
    @State private var fill: CGFloat = 0
    @ScaledMetric(relativeTo: .body) private var iconWidth: CGFloat = 26

    private var lines: [String] {
        [
            "Matching moves to \(model.level.title.lowercased()) level",
            model.limitations.isEmpty ? "Checking every move for impact" : "Swapping moves for \(model.limitations.map(\.reason).sorted().joined(separator: " and "))",
            "Setting \(model.workoutDays.count.counted("workout day")) a week",
            model.entitled ? "Building your \(model.goal.plan.title)" : "Putting the Classic Seven on your days",
        ]
    }

    var body: some View {
        StepScroll(title: "Building your plan") {
            ZStack {
                Circle().stroke(Theme.accentSoft, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: fill)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(decorative: "badge-calendar")
                    .resizable()
                    .scaledToFit()
                    .padding(44)
            }
            .frame(width: 200, height: 200)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(lines.indices, id: \.self) { index in
                    let isDone = index < done
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isDone ? Theme.done : Theme.muted.opacity(0.5))
                            .frame(width: iconWidth)
                            .contentTransition(.symbolEffect(.replace))
                        Text(lines[index])
                            .foregroundStyle(isDone ? Theme.ink : Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(Theme.Typeface.callout)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(Motion.quick, value: done)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: done)
        .task {
            withAnimation(reduceMotion ? nil : .linear(duration: Motion.building)) { fill = 1 }
            let pause = Motion.building / Double(lines.count + 1)
            for index in lines.indices {
                try? await Task.sleep(for: .seconds(pause))
                done = index + 1
            }
            try? await Task.sleep(for: .seconds(pause))
            // The step can leave the screen before it is done.
            guard !Task.isCancelled else { return }
            onDone()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Building your plan")
    }
}
