import SwiftUI

/// The rank calculator: pick an exercise, dial in a weight and reps, and see the tier that lift
/// would earn at your body weight, plus what the next tier asks for.
struct CalculatorPane: View {
    let index: ExerciseIndex
    let bodyweightKg: Double
    let units: WeightUnit
    @State private var exerciseID = ""
    @State private var weightKg = 60.0
    @State private var reps = 5

    private static let repRange = 1...50
    private static let weightRangeKg = 0.0...400.0

    var body: some View {
        let info = index.info(current)
        let standard = RankStandard.of(info.id, muscle: info.muscle)
        let isLoad = if case .load = standard { true } else { false }
        let tier = RankMath.tier(exerciseID: info.id, muscle: info.muscle,
                                 weightKg: isLoad ? weightKg : 0, reps: reps, bodyweightKg: bodyweightKg)
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            Text("Rank calculator")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            picker(name: info.name)
            TablePanel {
                if isLoad {
                    SettingsStepperRow(
                        title: "Weight", value: Formats.weightValue(weightKg, units), unit: units.rawValue,
                        detail: "Stepped by \(Formats.weightValue(units.toKilograms(units.step), units)) \(units.rawValue)",
                        canDecrease: weightKg > Self.weightRangeKg.lowerBound,
                        canIncrease: weightKg < Self.weightRangeKg.upperBound,
                        decrease: { stepWeight(by: -1) }, increase: { stepWeight(by: 1) }
                    )
                    TableDivider()
                }
                SettingsStepperRow(
                    title: "Reps", value: "\(reps)", unit: nil,
                    detail: isLoad ? "Reps at that weight, in one set" : "Clean reps in one set",
                    canDecrease: reps > Self.repRange.lowerBound, canIncrease: reps < Self.repRange.upperBound,
                    decrease: { reps -= 1 }, increase: { reps += 1 }
                )
            }
            result(tier: tier, info: info, standard: standard)
        }
        .onAppear { weightKg = units.toKilograms(units == .kg ? 60 : 135) }
        .sensoryFeedback(.selection, trigger: exerciseID) { old, _ in !old.isEmpty }
    }

    private var current: String { exerciseID.isEmpty ? (index.all.first?.id ?? "") : exerciseID }

    private func picker(name: String) -> some View {
        Menu {
            ForEach(index.grouped(matching: "")) { section in
                Section(section.muscle.rawValue) {
                    ForEach(section.exercises) { item in
                        Button(item.name) { exerciseID = item.id }
                    }
                }
            }
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text("Exercise")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Text(name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                }
                Spacer(minLength: Theme.Spacing.sm)
                Image(systemName: "chevron.up.chevron.down")
                    .font(Theme.Icon.chevron)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: Theme.Size.row)
            .cardBackground()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Exercise, \(name)")
        .accessibilityHint("Picks the exercise to rank")
    }

    private func result(tier: RankTier, info: ExerciseInfo, standard: RankStandard) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            RankCrest(tier: tier, size: Theme.Size.rankLarge)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("That lift earns")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text(tier.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(tier.ranksTint)
                    .contentTransition(.opacity)
                Text(nextLine(tier: tier, info: info, standard: standard))
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.numericText())
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .animation(Motion.quick, value: tier)
        .accessibilityElement(children: .combine)
    }

    private func nextLine(tier: RankTier, info: ExerciseInfo, standard: RankStandard) -> String {
        guard let next = tier.next else { return "Legend. Nothing above this one." }
        if let kg = RankMath.loadNeeded(for: next, exerciseID: info.id, muscle: info.muscle, bodyweightKg: bodyweightKg) {
            return "\(next.title) needs an estimated 1RM of \(Formats.weight(kg, units)) at \(Formats.weight(bodyweightKg, units)) body weight."
        }
        if case .reps(let target) = standard {
            let needed = Int((next.threshold * Double(target)).rounded(.up))
            return "\(next.title) needs \(Formats.count(needed, "clean rep", "clean reps")) in one set."
        }
        return "\(next.title) is the next step."
    }

    private func stepWeight(by direction: Double) {
        let shown = (units.fromKilograms(weightKg) / units.step).rounded() * units.step + direction * units.step
        let next = units.toKilograms(shown)
        weightKg = min(max(next, Self.weightRangeKg.lowerBound), Self.weightRangeKg.upperBound)
    }
}
