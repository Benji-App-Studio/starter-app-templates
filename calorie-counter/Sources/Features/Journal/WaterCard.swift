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
                Text(liters(glasses))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Menu {
                    Button("Change water goal", systemImage: "slider.horizontal.3", action: onSettings)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Water options")
            }
            Text("Goal: \(liters(goal))")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
                .padding(.top, -Theme.Spacing.sm)
            FlowLayout(spacing: Theme.Spacing.xxs) {
                ForEach(0..<goal, id: \.self) { index in
                    Button {
                        set(index + 1 == glasses ? index : index + 1)
                    } label: {
                        Art(index < glasses ? "glass-full" : "glass-empty", height: 36)
                            .frame(width: 32, height: Theme.Size.target)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Glass \(index + 1)")
                    .accessibilityValue(index < glasses ? "Full" : "Empty")
                }
            }
            if glasses >= goal {
                HStack(spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Bravo!")
                            .font(Theme.Typeface.bodyBold)
                            .foregroundStyle(Theme.ink)
                        Text("You reached today's goal. Drink more if you're thirsty or active.")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.body)
                    }
                    Spacer(minLength: 0)
                    Art("spot-trophy", height: 56)
                }
                .padding(Theme.Spacing.sm)
                .transition(.opacity)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.skyTint, in: .rect(cornerRadius: Theme.Radius.tile))
            }
        }
        .padding(Theme.Spacing.md)
        .outlinedCard()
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
