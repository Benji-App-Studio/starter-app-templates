import SwiftUI

/// Type a daily calorie goal: one big number on the number pad, Confirm, or go back to the goal
/// worked out from the quiz.
struct CalorieGoalSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var focused: Bool

    private var value: Int? { Int(text).flatMap { (1000...5000).contains($0) ? $0 : nil } }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Calorie goal")
                .font(Theme.Typeface.displaySmall)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                TextField("2000", text: $text)
                    .font(.system(size: 56, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .fixedSize()
                    .focused($focused)
                    .accessibilityLabel("Calories a day")
                Text("Cal")
                    .font(Theme.Typeface.lead)
                    .foregroundStyle(Theme.muted)
            }
            .padding(.vertical, Theme.Spacing.sm)
            if value == nil && !text.isEmpty {
                Text("Pick a goal between 1000 and 5000 Cal.")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.over)
            }
            Button("Confirm") {
                guard let value else { return }
                model.setDailyTarget(value == model.suggestedTarget ? nil : value)
                dismiss()
            }
            .buttonStyle(.primary)
            .disabled(value == nil)
            Button("Recalculate calorie goal (\(model.suggestedTarget) Cal)") {
                model.setDailyTarget(nil)
                dismiss()
            }
            .font(Theme.Typeface.callout)
            .underline()
            .foregroundStyle(Theme.muted)
            .frame(minHeight: Theme.Size.target)
            .disabled(!model.isCustomTarget)
        }
        .padding(Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(Theme.Radius.panel)
        .sensoryFeedback(.success, trigger: model.dailyTarget)
        .onAppear {
            text = String(model.dailyTarget)
            focused = true
        }
    }
}
