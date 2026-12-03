import SwiftData
import SwiftUI

/// "Add an activity": pick one, set the minutes, see the estimate, add it.
struct ActivitySheet: View {
    let day: Int
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var picked: Activity?
    @State private var minutes = 30

    var body: some View {
        NavigationStack {
            List(Activity.all) { activity in
                Button { picked = activity } label: {
                    Label(activity.name, systemImage: activity.systemImage)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
            .navigationTitle("Add an activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.skyTint, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .navigationDestination(item: $picked) { activity in
                detail(activity)
            }
        }
    }

    private func detail(_ activity: Activity) -> some View {
        let kg = model.answers.weightKg ?? 70
        let calories = activity.calories(minutes: minutes, weightKg: kg)
        return VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: activity.systemImage)
                .font(.system(size: 64))
                .foregroundStyle(Theme.carbs)
                .padding(.top, Theme.Spacing.xl)
                .accessibilityHidden(true)
            Text("- \(calories) Cal")
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(Theme.skyTint)
                .contentTransition(.numericText())
            Stepper(value: $minutes, in: 5...300, step: 5) {
                Text("Duration: \(minutes) min")
                    .font(Theme.Typeface.bodyBold)
                    .foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Text("A rough estimate from your weight and the activity's usual effort.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.gutter)
            Spacer()
            Button("Add this activity") {
                context.insert(ActivityLog(day: day, name: activity.name, minutes: minutes, calories: calories))
                dismiss()
            }
            .buttonStyle(.primary)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .navigationTitle(activity.name)
        .sensoryFeedback(trigger: minutes) { old, new in new > old ? .increase : .decrease }
    }
}
