import SwiftUI

/// After buying from the plans page: what is open now, and for a trial a reminder before it ends.
struct ProWelcomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var reminder = false
    @State private var notice: Notice?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image(decorative: "lumi-cheer")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 190)
                    .phaseAnimator(reduceMotion ? [0.0] : [0.0, 1.0]) { view, up in
                        view.offset(y: up * -16)
                    } animation: { _ in .easeInOut(duration: 0.45) }
                VStack(spacing: Theme.Spacing.xs) {
                    Text("Pro is open")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(trialDays.map { "Free for \($0) days. Thank you for trying it." } ?? "Thank you.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.features) { feature in FeatureRow(feature: feature) }
                }
                .card()
                if trialDays != nil {
                    Toggle(isOn: $reminder) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Remind me before it ends").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                            Text("One reminder on the day before.").font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
                        }
                    }
                    .card()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "To my line") {
                model.paywallDismissed = true
                model.showsProWelcome = false
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .noticeAlert($notice)
        .onAppear { reminder = model.trialReminder }
        .onChange(of: reminder) { _, on in Task { await remind(on) } }
    }

    private var trialDays: Int? { model.purchased?.trialDays }

    private func remind(_ on: Bool) async {
        guard on, let trialDays else {
            model.trialReminder = false
            return Reminders.cancelTrialReminder()
        }
        guard await Reminders.requestPermission() == .granted else {
            reminder = false
            notice = Notice(title: "Alerts are off", message: "Turn them on for \(AppConfig.name) in the Settings app.")
            return
        }
        model.trialReminder = true
        await Reminders.scheduleTrialReminder(trialDays: trialDays)
    }
}
