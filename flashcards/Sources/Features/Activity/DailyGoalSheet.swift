import SwiftUI

struct DailyGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model

    static let options = [5, 10, 20, 30, 50]

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Self.options, id: \.self) { goal in
                    let isSelected = model.dailyGoal == goal
                    Button {
                        model.dailyGoal = goal
                    } label: {
                        HStack {
                            Text("Study \(goal) cards").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                            Spacer()
                            Text(label(goal)).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 56)
                        .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
                        }
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
                Spacer()
                PrimaryButton(title: "Save") { dismiss() }
            }
            .padding(Theme.Spacing.gutter)
            .background(Theme.background)
            .navigationTitle("Daily goal")
            .navigationBarTitleDisplayMode(.inline)
            .animation(Motion.quick, value: model.dailyGoal)
            .haptic(.selection, trigger: model.dailyGoal)
        }
        .presentationDetents([.large])
    }

    private func label(_ goal: Int) -> String {
        switch goal {
        case ...5: "Casual"
        case ...10: "Steady"
        case ...20: "Serious"
        case ...30: "Intense"
        default: "Exam mode"
        }
    }
}
