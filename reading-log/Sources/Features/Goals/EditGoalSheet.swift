import SwiftUI

/// "Edit goal": a new number for the goal. The daily goal can count minutes or pages.
struct EditGoalSheet: View {
    let kind: GoalKind
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var unit: GoalUnit = .minutes
    @State private var saves = 0
    @FocusState private var isTyping: Bool

    private var value: Int? {
        guard let number = Int(text), number > 0 else { return nil }
        return number
    }

    private var prompt: String {
        switch kind {
        case .daily: "Enter the new number of \(unit.noun)!"
        case .monthly: "Enter the hours you want to read each month!"
        case .yearly: "Enter the books you want to finish each year!"
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Edit \(kind.title.lowercased())", symbol: "target") { dismiss() }
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(prompt)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                if kind == .daily {
                    SegmentBar(options: GoalUnit.allCases, title: { $0.title.uppercased() }, selection: $unit)
                }
                FormField(title: "Goal", text: $text, keyboard: .numberPad)
                    .focused($isTyping)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            PrimaryButton(title: "Edit goal", isEnabled: value != nil, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.sm)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear {
            unit = model.dailyUnit
            switch kind {
            case .daily: text = String(model.dailyGoal)
            case .monthly: text = String(model.monthlyHours)
            case .yearly: text = String(model.yearlyBooks)
            }
            isTyping = true
        }
    }

    private func save() {
        guard let value else { return }
        switch kind {
        case .daily:
            model.dailyUnit = unit
            model.dailyGoal = min(value, 1440)
        case .monthly:
            model.monthlyHours = min(value, 744)
        case .yearly:
            model.yearlyBooks = min(value, 999)
        }
        saves += 1
        dismiss()
    }
}
