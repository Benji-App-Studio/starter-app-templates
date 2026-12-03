import SwiftData
import SwiftUI

/// The water challenge: tap a glass to fill up to it, tap the last full one to empty it.
struct WaterCard: View {
    let day: Int
    let goal: Int
    let onSettings: () -> Void
    @Query private var logs: [WaterLog]
    @Environment(\.modelContext) private var context

    init(day: Int, goal: Int, onSettings: @escaping () -> Void) {
        self.day = day
        self.goal = goal
        self.onSettings = onSettings
        _logs = Query(filter: #Predicate<WaterLog> { $0.day == day })
    }

    private var glasses: Int { logs.first?.glasses ?? 0 }

    /// A glass is 250 ml. Shown in litres as given, so the locale does not turn it into cubic inches.
    private func liters(_ count: Int) -> String {
        Measurement(value: Double(count) * 0.25, unit: UnitVolume.liters)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0...2))))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Water Challenge")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(liters(glasses)) / \(liters(goal))")
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                IconButton(title: "Water settings", systemImage: "gearshape", action: onSettings)
                    .foregroundStyle(Theme.muted)
            }
            HStack(spacing: 0) {
                ForEach(0..<goal, id: \.self) { index in
                    Button {
                        set(index + 1 == glasses ? index : index + 1)
                    } label: {
                        Art(index < glasses ? "glass-full" : "glass-empty", height: 40)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Glass \(index + 1)")
                    .accessibilityValue(index < glasses ? "Full" : "Empty")
                }
            }
            if glasses >= goal {
                HStack(spacing: Theme.Spacing.sm) {
                    Art("spot-trophy", height: 44)
                    Text("Bravo! You reached today's water goal.")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .padding(Theme.Spacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.skyTint, in: .rect(cornerRadius: Theme.Radius.tile))
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .sensoryFeedback(.increase, trigger: glasses)
    }

    private func set(_ count: Int) {
        if let log = logs.first {
            log.glasses = count
        } else {
            context.insert(WaterLog(day: day, glasses: count))
        }
    }
}
