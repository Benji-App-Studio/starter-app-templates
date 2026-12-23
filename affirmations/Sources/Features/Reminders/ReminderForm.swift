import SwiftUI

/// How many reminders a day and between which times. Used in onboarding and in Profile.
/// The count sits in its own card; start and end share one card with a hairline between them.
struct ReminderForm: View {
    @Environment(FeedSettings.self) private var settings
    @State private var start = Date.now
    @State private var end = Date.now
    @State private var loaded = false

    private var plan: ReminderPlan { settings.state.reminders }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Text("How many")
                    .frame(maxWidth: .infinity, alignment: .leading)
                StepButton(symbol: "minus", label: "Fewer", isEnabled: plan.count > ReminderPlan.countRange.lowerBound) {
                    settings.state.reminders.count -= 1
                }
                Text("\(plan.count)x")
                    .font(Theme.Typeface.callout.weight(.medium))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(plan.count)))
                    .frame(minWidth: 52)
                    .accessibilityLabel("\(plan.count) a day")
                StepButton(symbol: "plus", label: "More", isEnabled: plan.count < ReminderPlan.countRange.upperBound) {
                    settings.state.reminders.count += 1
                }
            }
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.xxs)
            .frame(minHeight: Theme.Size.formRow)
            .fieldCard()
            .animation(Motion.quick, value: plan.count)
            .sensoryFeedback(trigger: plan.count) { old, new in new > old ? .increase : .decrease }

            VStack(spacing: 0) {
                DatePicker("Start at", selection: $start, displayedComponents: .hourAndMinute)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.formRow)
                Rectangle()
                    .fill(Theme.hairline)
                    .frame(height: 1)
                    .padding(.horizontal, Theme.Spacing.md)
                DatePicker("End at", selection: $end, displayedComponents: .hourAndMinute)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.formRow)
            }
            .fieldCard()
        }
        .font(Theme.Typeface.callout)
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

/// A small dark square with − or +, inside a full 44 pt target.
private struct StepButton: View {
    let symbol: String
    let label: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.callout.weight(.bold))
                .foregroundStyle(Theme.onAction)
                .frame(width: 34, height: 34)
                .background(Theme.action, in: .rect(cornerRadius: 9))
                .opacity(isEnabled ? 1 : 0.3)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
}
