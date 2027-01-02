import SwiftData
import SwiftUI

/// Height and age, and weight until the first one is written down. They are used for the energy of a day and the weight goal, and stay on the phone.
struct BodyView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SheetPage(title: "About your body", note: "For the number in the kitchen and your weight goal. It stays on this phone.") {
            BodyForm()
        } foot: {
            MainButton(title: "Done") { dismiss() }
        }
        .onAppear { BodyForm.fill(model) }
    }
}

/// The form itself, in Me and at the first start. It asks only what is used: age and movement for the energy of a day, a
/// goal for the weight.
struct BodyForm: View {
    @Environment(AppModel.self) private var model
    @Query private var weights: [WeightEntry]
    @State private var height = 170.0
    @State private var weight = 72.0
    @State private var target = 68.0
    @State private var birthday = Date.now
    @State private var hasGoal = false
    @State private var isLoaded = false

    private var metric: Bool { model.profile.usesMetric }
    private var lowest: Double { model.profile.lowestTargetKg ?? 40 }

    var body: some View {
        Group {
            RowCard {
                choice("Units", Profile.Key.units, [("metric", "kg, cm"), ("imperial", "lb, ft")], metric ? "metric" : "imperial")
                if model.profile.keepsMeals {
                    RowLine()
                    DatePicker("Birthday", selection: $birthday, in: ...Date.now, displayedComponents: .date).frame(minHeight: Theme.Size.row)
                    RowLine()
                    choice("For the formula", Profile.Key.gender, [("female", "Female"), ("male", "Male"), ("other", "Neither")], model.profile.gender ?? "other")
                    RowLine()
                    choice("Your days", Profile.Key.activity, [("low", "Mostly sitting"), ("sometimes", "Some walking"), ("most", "Active"), ("athlete", "Very active")], model.profile.activity)
                }
            }
            Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                CardTitle("Height")
                MeasureDial(kind: .height, metric: metric, value: $height)
            }
            // With a first weight written down, the weight card in Me is the one place for it.
            if weights.isEmpty {
                Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                    CardTitle("Weight")
                    MeasureDial(kind: .weight, metric: metric, value: $weight)
                }
            }
            if !model.profile.keepsWeight {
                EmptyView()
            } else if model.profile.needsCare {
                Text("There is no weight goal for you. Talk to your doctor first.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary).padding(.horizontal, Theme.Spacing.xs)
            } else {
                Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                    Toggle("I have a weight goal", isOn: $hasGoal.animation(Motion.arrive)).tint(Theme.accent).frame(minHeight: Theme.Size.hit)
                    if hasGoal {
                        MeasureDial(kind: .weight, metric: metric, value: $target)
                        if target < lowest - 0.05 {
                            ProblemText("For your height, \(Units.weight(lowest, metric: metric)) is the lowest healthy weight. Choose more than that.")
                        }
                    }
                }
            }
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accentInk)
        .onAppear(perform: load)
        .onChange(of: height) { save(height, Profile.Key.height) }
        .onChange(of: weight) { save(weight, Profile.Key.weight) }
        .onChange(of: birthday) { if isLoaded { model.setAnswer(Profile.text(from: birthday), for: Profile.Key.birthday) } }
        .onChange(of: target) { saveGoal() }
        .onChange(of: hasGoal) { saveGoal() }
    }

    private func choice(_ title: String, _ key: String, _ options: [(id: String, name: String)], _ selected: String) -> some View {
        FormRow(title: title) {
            Menu {
                ForEach(options, id: \.id) { option in
                    Button { model.setAnswer(option.id, for: key) } label: { if option.id == selected { Label(option.name, systemImage: "checkmark") } else { Text(option.name) } }
                }
            } label: {
                HStack(spacing: 5) {
                    Text(options.first { $0.id == selected }?.name ?? "Choose").lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.bold))
                }
                .foregroundStyle(Theme.accentInk)
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
            }
        }
    }

    /// Writes what the form shows at first, so the numbers work even when nothing is moved.
    static func fill(_ model: AppModel) {
        var answers = model.answers
        if answers[Profile.Key.height] == nil { answers[Profile.Key.height] = "170" }
        if answers[Profile.Key.weight] == nil { answers[Profile.Key.weight] = "72" }
        if model.profile.keepsMeals, answers[Profile.Key.birthday] == nil { answers[Profile.Key.birthday] = "1995-06-15" }
        if answers != model.answers { model.answers = answers }
    }

    private func load() {
        let profile = model.profile
        height = profile.heightCm ?? 170
        weight = profile.startWeightKg ?? 72
        birthday = profile.birthday ?? Profile.date(from: "1995-06-15") ?? .now
        target = profile.targetKg ?? max(weight - 4, lowest)
        hasGoal = profile.targetKg != nil
        Task { isLoaded = true }
    }

    private func save(_ value: Double, _ key: String) {
        if isLoaded { model.setAnswer(value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(Locale(identifier: "en_US_POSIX"))), for: key) }
    }

    /// A goal under the healthy range is shown with its problem, but never saved.
    private func saveGoal() {
        guard isLoaded else { return }
        guard hasGoal else { return model.setAnswer(nil, for: Profile.Key.target) }
        if target >= lowest - 0.05 { save(target, Profile.Key.target) }
    }
}
