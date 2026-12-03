import SwiftUI

/// My goals: the daily calorie goal, set by hand or recalculated from the answers.
struct GoalsView: View {
    @Environment(AppModel.self) private var model
    @State private var draft = 2000

    var body: some View {
        Form {
            Section {
                Stepper(value: $draft, in: 1200...4000, step: 10) {
                    Text("\(draft) Cal a day").font(Theme.Typeface.bodyBold)
                }
                .onChange(of: draft) { _, value in
                    if value != model.dailyTarget { model.setDailyTarget(value) }
                }
                Button("Recalculate calorie goal") {
                    model.setDailyTarget(nil)
                    draft = model.dailyTarget
                }
                .disabled(!model.isCustomTarget)
            } header: {
                Text("Calorie goal")
            } footer: {
                Text("Suggested from your answers: \(model.suggestedTarget) Cal.")
            }
            Section("Macro goals") {
                LabeledContent("Carbs", value: "\(Int(model.macroTargets.carbs)) g")
                LabeledContent("Protein", value: "\(Int(model.macroTargets.protein)) g")
                LabeledContent("Fat", value: "\(Int(model.macroTargets.fat)) g")
            }
        }
        .navigationTitle("My goals")
        // Only stepper presses (10 Cal), not the goal loaded on appear or a recalculation.
        .sensoryFeedback(trigger: draft) { old, new in
            abs(new - old) == 10 ? (new > old ? .increase : .decrease) : nil
        }
        .onAppear { draft = model.dailyTarget }
    }
}
