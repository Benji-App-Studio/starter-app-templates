import SwiftData
import SwiftUI

/// Glasses of water. One tap on the glass or the plus is one glass.
struct WaterTile: View {
    let day: Int
    let log: WaterLog?
    let goal: Int
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var glasses: Int { log?.glasses ?? 0 }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("Water").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { change(1) } label: {
                WaterGlass(level: min(Double(glasses) / Double(max(goal, 1)), 1))
                    .frame(width: 62, height: 78)
                    .contentShape(.rect)
            }
            .buttonStyle(.press)
            .accessibilityHidden(true)
            .animation(Motion.reduced(Motion.growBack, reduceMotion), value: glasses)
            Text("\(glasses) of \(goal.counted("glass", "glasses"))")
                .font(Theme.Typeface.calloutStrong.monospacedDigit())
                .foregroundStyle(Theme.body)
                .contentTransition(.numericText(value: Double(glasses)))
                .animation(Motion.quick, value: glasses)
            Spacer(minLength: 0)
            HStack(spacing: Theme.Spacing.xs) {
                RoundButton(title: "One glass less", symbol: "minus", fill: Theme.inset) { change(-1) }
                    .disabled(glasses == 0)
                    .opacity(glasses == 0 ? 0.4 : 1)
                Spacer(minLength: 0)
                RoundButton(title: "One glass more", symbol: "plus", fill: Theme.inset) { change(1) }
            }
        }
        .frame(maxHeight: .infinity)
        .card()
        .accessibilityElement(children: .contain)
        .sensoryFeedback(.impact(weight: .light), trigger: glasses)
    }

    private func change(_ step: Int) {
        let next = max(0, min(30, glasses + step))
        if let log { log.glasses = next } else if next > 0 { context.insert(WaterLog(day: day, glasses: next)) }
        try? context.save()
    }
}
