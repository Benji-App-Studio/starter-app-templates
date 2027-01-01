import SwiftData
import SwiftUI

/// Choose what, choose how long. What is already there can be taken out again.
struct ActivitySheet: View {
    let day: Int
    let entries: [ActivityLog]
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @State private var picked = "walking"
    @State private var minutes = 30

    private var activity: Activity { Activity.all.first { $0.id == picked } ?? Activity.all[0] }
    private var calories: Int { activity.calories(minutes: minutes, weightKg: weights.first?.kg ?? model.answers.weightKg ?? 70) }

    var body: some View {
        SheetPage(title: "Moving") {
            if !entries.isEmpty {
                VStack(spacing: 0) {
                    ForEach(entries) { entry in
                        if entry != entries.first { RowLine() }
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(entry.name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                                Text("\(entry.minutes) min, about \(entry.calories) kcal").font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            RoundButton(title: "Remove \(entry.name)", symbol: "trash", fill: Theme.inset) { remove(entry) }
                        }
                        .padding(.leading, Theme.Spacing.md)
                        .padding(.trailing, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xs)
                    }
                }
                .card(padding: 0)
            }
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(Activity.all) { option in
                    Button { picked = option.id } label: {
                        Label(option.name, systemImage: option.systemImage)
                            .font(Theme.Typeface.calloutStrong)
                            .foregroundStyle(picked == option.id ? Theme.onButton : Theme.ink)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.target)
                            .background(picked == option.id ? Theme.button : Theme.card, in: .capsule)
                            .contentShape(.capsule)
                    }
                    .buttonStyle(.press)
                    .accessibilityAddTraits(picked == option.id ? .isSelected : [])
                }
            }
            .sensoryFeedback(.selection, trigger: picked)
            VStack(spacing: Theme.Spacing.xs) {
                AmountStepper(text: "\(minutes) min", name: "Minutes", canLess: minutes > 5, canMore: minutes < 300,
                              onLess: { minutes -= 5 }, onMore: { minutes += 5 })
                Text("about \(calories.formatted()) kcal. This is an estimate for your weight.")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .card()
        } foot: {
            Button("Add \(activity.name.lowercased())") {
                context.insert(ActivityLog(day: day, name: activity.name, minutes: minutes, calories: calories))
                try? context.save()
                dismiss()
            }
            .buttonStyle(.primary)
        }
    }

    private func remove(_ entry: ActivityLog) {
        withAnimation(Motion.step) { context.delete(entry) }
        try? context.save()
    }
}
