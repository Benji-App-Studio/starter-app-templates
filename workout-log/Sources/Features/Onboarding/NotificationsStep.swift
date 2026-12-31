import SwiftUI

/// "Want a preview of your workout on training days?": the mock notification and a time wheel
/// (hour, minute, AM/PM). The pinned button asks for permission and schedules the previews.
struct NotificationsStep: View {
    @Bindable var flow: OnboardingFlow
    @State private var hour = 9
    @State private var minute = 0
    @State private var isPM = 0

    var body: some View {
        QuestionPage(bubble: OnboardingConfig.notificationsBubble) {
            RackStack(alignment: .center, spacing: Theme.Spacing.xl) {
                NotificationPreview()
                HStack(spacing: 0) {
                    WheelPicker(values: Array(1...12), selection: $hour, showsPill: false)
                    WheelPicker(values: Array(stride(from: 0, to: 60, by: OnboardingConfig.minuteStep)),
                                selection: $minute, showsPill: false) { value in
                        value < 10 ? "0\(value)" : String(value)
                    }
                    WheelPicker(values: [0, 1], selection: $isPM, showsPill: false) { value in
                        value == 0 ? OnboardingConfig.am : OnboardingConfig.pm
                    }
                }
                .background {
                    Capsule().fill(Theme.accent).frame(height: Theme.Size.wheelRow)
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(OnboardingConfig.reminderTimeLabel)
            }
        }
        .onAppear {
            let hours = flow.reminderMinutes / 60
            hour = hours % 12 == 0 ? 12 : hours % 12
            minute = (flow.reminderMinutes % 60) / OnboardingConfig.minuteStep * OnboardingConfig.minuteStep
            isPM = hours >= 12 ? 1 : 0
        }
        .onChange(of: [hour, minute, isPM]) {
            flow.reminderMinutes = ((hour % 12) + isPM * 12) * 60 + minute
        }
    }
}
