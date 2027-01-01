import SwiftUI

/// The hours, and the start of a running fast when the button was pressed too late.
struct FastingSheet: View {
    @Environment(AppModel.self) private var model
    @State private var start = Date.now
    @State private var lock: PremiumLock?

    var body: some View {
        SheetPage(title: "Fasting hours") {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(FastingPlan.all) { plan in
                    AnswerRow(option: QuizOption("\(plan.hours)", plan.isPremium && !model.entitled ? "\(plan.title), Premium" : plan.title, plan.detail),
                              isPicked: model.fastingHours == plan.hours) {
                        if plan.isPremium, !model.entitled { lock = .longFast } else { model.fastingHours = plan.hours }
                    }
                }
            }
            if model.fastStart != nil {
                DatePicker("Started", selection: $start, in: Date.now.addingTimeInterval(-48 * 3600)...Date.now)
                    .font(Theme.Typeface.strong)
                    .foregroundStyle(Theme.ink)
                    .card()
            }
            Text("Water, tea and black coffee are fine. Stop when you feel dizzy or unwell. Fasting is not for children, in pregnancy, with an eating disorder, or with diabetes without your doctor.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear { start = model.fastStart ?? .now }
        .onChange(of: start) { _, next in if model.fastStart != nil, next != model.fastStart { model.fastStart = next } }
        .sensoryFeedback(.selection, trigger: model.fastingHours)
        .paywall($lock)
    }
}
