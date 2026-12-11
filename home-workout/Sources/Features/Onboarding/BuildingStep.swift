import SwiftUI

/// Step 12: a short "building your plan" moment that lists what the answers changed, line by line,
/// then moves on by itself.
struct BuildingStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var done = 0
    @ScaledMetric(relativeTo: .title3) private var iconWidth: CGFloat = 32

    private var lines: [(symbol: String, text: String)] {
        [
            ("figure.strengthtraining.functional", "Matching moves to \(model.level.title.lowercased()) level"),
            ("arrow.triangle.swap", model.limitations.isEmpty ? "Checking every move for impact" : "Swapping moves for \(model.limitations.map(\.reason).sorted().joined(separator: " and "))"),
            ("calendar", "Setting \(model.workoutDays.count) workout days a week"),
            ("list.bullet.rectangle", "Building your \(model.goal.plan.title)"),
        ]
    }

    var body: some View {
        StepScroll {
            PartnerArt(partner: model.partner, pose: "ready")
                .artHeight(220)
                .frame(maxWidth: .infinity)
            StepTitle(title: "Building your plan")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(lines.indices, id: \.self) { index in
                    let isDone = index < done
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: isDone ? "checkmark.circle.fill" : lines[index].symbol)
                            .font(.title3)
                            .foregroundStyle(isDone ? Theme.accent : Theme.muted)
                            .frame(width: iconWidth)
                            .contentTransition(.symbolEffect(.replace))
                        Text(lines[index].text)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(isDone ? Theme.ink : Theme.muted)
                    }
                }
            }
            .card()
            .animation(Motion.quick, value: done)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: done)
        .task {
            let pause = Motion.building / Double(lines.count + 1)
            for index in lines.indices {
                try? await Task.sleep(for: .seconds(pause))
                done = index + 1
            }
            try? await Task.sleep(for: .seconds(pause))
            onDone()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Building your plan")
    }
}
