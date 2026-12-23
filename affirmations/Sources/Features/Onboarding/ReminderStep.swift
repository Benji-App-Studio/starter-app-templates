import SwiftUI

/// The reminder warm-up: a sample notification and the schedule. "Allow and save" on the
/// onboarding screen brings up the system prompt; the flow goes on whatever the answer.
struct ReminderStep: View {
    let step: OnboardingStep
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var delivered = false

    private var sample: String {
        let profile = model.profile
        let line = profile.hasName
            ? AffirmationLibrary.all.first(where: \.needsName)
            : AffirmationLibrary.line(id: "growth-001")
        return line?.rendered(name: profile.trimmedName) ?? "I can do the next small thing."
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: step.title, subtitle: step.subtitle)
                NotificationPreview(text: sample)
                    .opacity(delivered ? 1 : 0)
                    .offset(y: delivered || reduceMotion ? 0 : -Motion.rise * 2)
                    .animation(Motion.banner.delay(0.25), value: delivered)
                ReminderForm()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .onAppear { delivered = true }
    }
}
