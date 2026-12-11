import SwiftUI

/// Step 13: a short build moment that lists the real plan as it is put together.
struct BuildingStep: View {
    let lines: [String]
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(emphasis: "Building your plan")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Image(systemName: index < shown ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(index < shown ? Theme.Dusk.coral : Theme.Dusk.secondary)
                            .contentTransition(.symbolEffect(.replace))
                        Text(line)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(index < shown ? Theme.Dusk.ink : Theme.Dusk.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.md)
            .background(Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .task {
            for index in lines.indices {
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 200 : 350))
                withAnimation(Motion.quick) { shown = index + 1 }
            }
            try? await Task.sleep(for: .milliseconds(450))
            onDone()
        }
        .sensoryFeedback(.selection, trigger: shown)
    }
}
