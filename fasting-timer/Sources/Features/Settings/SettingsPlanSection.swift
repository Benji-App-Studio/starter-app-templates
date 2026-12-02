import SwiftUI

/// The plan first: the chips, the plan drawn as a 24-hour dial with its two windows, and the usual
/// start time that turns the dial. Settings sets the plan for the next fast; the timer's chips also
/// move a running one.
struct SettingsPlanSection: View {
    @Environment(FastingPreferences.self) private var preferences

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(title: "Your plan")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.sm)
            ProtocolPicker(selection: preferences.protocolID, onSelect: selectPlan)
            PlanDial(plan: preferences.plan, startHour: preferences.startHour, startMinute: preferences.startMinute)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
            StartTimeControl()
                .settingsRow()
                .padding(.horizontal, Theme.Spacing.gutter)
        }
    }

    private func selectPlan(_ plan: FastingProtocol) {
        preferences.protocolID = plan.id
    }
}
