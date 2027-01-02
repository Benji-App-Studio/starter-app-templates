import SwiftData
import SwiftUI

/// The water of today, when one glass more or less is not enough.
struct WaterView: View {
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var waters: [DayLog]

    private var water: Int { waters.first { $0.day == clock.today }?.waterMilliliters ?? 0 }
    private var metric: Bool { model.profile.usesMetric }

    var body: some View {
        SheetPage(title: "Water today", note: "Water, and tea or coffee without milk and sugar, are fine while the candle burns.") {
            Card {
                HStack(spacing: Theme.Spacing.lg) {
                    GlassShape(level: min(1, Double(water) / Double(model.profile.waterGoalMl))).frame(width: 64, height: 88)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Units.water(water, metric: metric)).font(Theme.Typeface.title).contentTransition(.numericText(value: Double(water)))
                        Text("of \(Units.water(model.profile.waterGoalMl, metric: metric))").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                HStack(spacing: Theme.Spacing.sm) {
                    change("minus", "One glass less", -WaterLog.glass).disabled(water == 0).opacity(water == 0 ? 0.4 : 1)
                    change("plus", "One glass more", WaterLog.glass)
                }
            }
            .animation(Motion.amount, value: water)
            .foregroundStyle(Theme.ink)
        } foot: {
            MainButton(title: "Done") { dismiss() }
        }
        .presentationDetents([.medium, .large])
        .sensoryFeedback(.impact(weight: .light), trigger: water)
    }

    private func change(_ symbol: String, _ name: String, _ amount: Int) -> some View {
        Button { WaterLog.add(amount, on: clock.today, context: context) } label: {
            Image(systemName: symbol).font(.headline.weight(.bold)).frame(maxWidth: .infinity, minHeight: 50).background(Theme.well, in: .capsule).contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel(name)
    }
}
