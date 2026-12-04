import SwiftData
import SwiftUI

/// "Fast plan": the plans grouped Beginner / Regular / Expert, the usual start time and the
/// reminders. Expert plans need a subscription.
struct FastPlanView: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Query(filter: #Predicate<Fast> { $0.endedAt == nil }) private var running: [Fast]
    @State private var startTime = Date.now
    @State private var lockedTaps = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ForEach(FastingLevel.allCases, id: \.self) { level in
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: level.title)
                        ForEach(FastingProtocol.all.filter { $0.level == level }) { plan in
                            PlanRow(plan: plan, isSelected: preferences.protocolID == plan.id,
                                    isLocked: !plan.isFree && !model.entitled) { select(plan) }
                        }
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "Usual start")
                    DatePicker("Fasts start at", selection: $startTime, displayedComponents: .hourAndMinute)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .card()
                    Text("Your eating window ends here and the fast begins. It's set from your onboarding answers.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Fast plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .sensoryFeedback(.selection, trigger: preferences.protocolID)
        .sensoryFeedback(.warning, trigger: lockedTaps)
        .onAppear { startTime = FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute) }
        .onChange(of: startTime) { _, value in
            let calendar = Calendar.current
            Task {
                await FastActions.setStartTime(hour: calendar.component(.hour, from: value),
                                               minute: calendar.component(.minute, from: value), preferences: preferences)
            }
        }
    }

    private func select(_ plan: FastingProtocol) {
        guard plan.isFree || model.entitled else {
            lockedTaps += 1
            model.presentPaywall()
            return
        }
        Task { await FastActions.changePlan(to: plan, active: running.first, preferences: preferences) }
    }
}
