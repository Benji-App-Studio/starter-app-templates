import SwiftUI

/// My goals: the daily calorie goal (tap to type a new one) and the macro goals that follow from it.
struct GoalsView: View {
    @Environment(AppModel.self) private var model
    @State private var editsGoal = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Calorie goal")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .padding(.leading, Theme.Spacing.xxs)
                Button { editsGoal = true } label: {
                    SettingsRow(title: "\(model.dailyTarget) Cal a day",
                                subtitle: model.isCustomTarget ? "Set by you" : "Suggested from your answers",
                                trailing: "pencil")
                }
                .buttonStyle(PressStyle())
                Text("Macro goals")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, Theme.Spacing.lg)
                    .padding(.leading, Theme.Spacing.xxs)
                macro("Fat", model.macroTargets.fat, Theme.fat)
                macro("Protein", model.macroTargets.protein, Theme.protein)
                macro("Carbs", model.macroTargets.carbs, Theme.carbs)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.card.ignoresSafeArea())
        .navigationTitle("My goals")
        .sheet(isPresented: $editsGoal) { CalorieGoalSheet() }
    }

    private func macro(_ name: String, _ grams: Double, _ color: Color) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(name)
                .font(Theme.Typeface.bodyBold)
                .foregroundStyle(Theme.ink)
            Spacer()
            Text("\(Int(grams.rounded())) g")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .monospacedDigit()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 54)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
        .accessibilityElement(children: .combine)
    }
}
