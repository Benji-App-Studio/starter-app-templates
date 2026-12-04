import SwiftData
import SwiftUI

/// Water for today: glasses filling toward the goal, +250 ml and −250 ml.
struct WaterSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var logs: [DayLog]
    @State private var changes = 0

    private static let glass = 250
    private var today: Int { logs.first { $0.day == FastCalendar.dayNumber(.now) }?.waterMilliliters ?? 0 }
    private var goal: Int { model.profile.waterGoalMl }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            SheetHeader(title: "Water") { dismiss() }
            Mascot(pose: .water, size: Theme.Size.stepArt)
            Text("\(today) ml")
                .font(Theme.Typeface.bigNumber.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(today)))
            Text("of \(goal) ml today").font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: Theme.Spacing.xs) {
                ForEach(0..<max(goal / Self.glass, 1), id: \.self) { index in
                    Image(systemName: index < today / Self.glass ? "drop.fill" : "drop")
                        .font(.title3)
                        .foregroundStyle(Theme.water)
                }
            }
            .accessibilityHidden(true)
            Spacer(minLength: 0)
            HStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "− 250 ml", isEnabled: today > 0, fill: Theme.surface, ink: Theme.ink) { add(-Self.glass) }
                PrimaryButton(title: "+ 250 ml", fill: Theme.water) { add(Self.glass) }
            }
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.large])
        .animation(Motion.value, value: today)
        .sensoryFeedback(.impact(weight: .light), trigger: changes)
        .sensoryFeedback(.success, trigger: today >= goal) { old, new in !old && new }
    }

    private func add(_ milliliters: Int) {
        DayLogs.addWater(milliliters, in: context)
        changes += 1
    }
}
