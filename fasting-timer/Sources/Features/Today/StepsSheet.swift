import SwiftData
import SwiftUI

/// Steps for today, typed in (the template does not read Health data).
struct StepsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var steps = ""
    @State private var saves = 0
    @FocusState private var focused: Bool

    private var value: Int? { Int(steps.filter(\.isNumber)) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            SheetHeader(title: "Steps today") { dismiss() }
            TextField("0", text: $steps)
                .keyboardType(.numberPad)
                .font(Theme.Typeface.bigNumber)
                .focused($focused)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 80)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            Text("Your goal is \(model.profile.stepGoal.formatted()) steps, set from your activity level.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            Spacer()
            PrimaryButton(title: "Save", isEnabled: value != nil, action: save)
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.medium])
        .sensoryFeedback(.success, trigger: saves)
        .onAppear {
            let current = DayLogs.log(in: context).steps
            steps = current > 0 ? String(current) : ""
            focused = true
        }
    }

    private func save() {
        guard let value else { return }
        DayLogs.log(in: context).steps = value
        saves += 1
        dismiss()
    }
}
