import SwiftUI

/// How many reminders a day and between which times. Used in onboarding and in Profile.
struct ReminderForm: View {
    @Environment(FeedSettings.self) private var settings
    @State private var start = Date.now
    @State private var end = Date.now
    @State private var loaded = false

    private var plan: ReminderPlan { settings.state.reminders }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                Text("How many")
                    .frame(maxWidth: .infinity, alignment: .leading)
                StepButton(symbol: "minus", label: "Fewer", isEnabled: plan.count > ReminderPlan.countRange.lowerBound) {
                    settings.state.reminders.count -= 1
                }
                Text("\(plan.count)x")
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(plan.count)))
                    .frame(minWidth: 44)
                    .accessibilityLabel("\(plan.count) a day")
                StepButton(symbol: "plus", label: "More", isEnabled: plan.count < ReminderPlan.countRange.upperBound) {
                    settings.state.reminders.count += 1
                }
            }
            .formRow()
            .animation(Motion.quick, value: plan.count)
            .sensoryFeedback(trigger: plan.count) { old, new in new > old ? .increase : .decrease }

            DatePicker("Start at", selection: $start, displayedComponents: .hourAndMinute)
                .formRow()
            DatePicker("End at", selection: $end, displayedComponents: .hourAndMinute)
                .formRow()
        }
        .font(Theme.Typeface.body)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accent)
        .onAppear(perform: load)
        .onChange(of: start) { _, new in if loaded { settings.state.reminders.start = minutes(of: new) } }
        .onChange(of: end) { _, new in if loaded { settings.state.reminders.end = minutes(of: new) } }
    }

    private func load() {
        start = date(minutes: plan.start)
        end = date(minutes: plan.end)
        loaded = true
    }

    private func minutes(of date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private func date(minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }
}

private struct StepButton: View {
    let symbol: String
    let label: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.onAction)
                .frame(width: 36, height: 36)
                .background(Theme.action, in: .rect(cornerRadius: Theme.Radius.chip))
                .opacity(isEnabled ? 1 : 0.35)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
}

private extension View {
    func formRow() -> some View {
        padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.optionRow)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }
}
