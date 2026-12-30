import SwiftUI

/// Step 13: optional Apple Health saving. Off by default; iOS asks for permission only when the
/// switch is turned on.
struct HealthStep: View {
    @Environment(AppModel.self) private var model
    @State private var isOn = false
    @State private var health = HealthWriter()
    @State private var notice: Notice?

    var body: some View {
        StepScroll(title: "Save workouts to Apple Health?",
                   caption: "Each finished workout is added with its length and an estimate of active energy. \(AppConfig.name) reads nothing from Health.") {
            Image(systemName: "heart.fill")
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 128, height: 128)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityHidden(true)
            if HealthWriter.isAvailable {
                GroupedRows {
                    Toggle(isOn: $isOn) {
                        Text("Save to Apple Health")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                    }
                }
            } else {
                Text("Apple Health is not available on this device.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .noticeAlert($notice)
        .onAppear { isOn = model.healthOn }
        .onChange(of: isOn) { _, wantsOn in
            guard wantsOn != model.healthOn else { return }
            if wantsOn {
                Task {
                    let allowed = await health.requestAccess()
                    model.healthOn = allowed
                    if !allowed {
                        isOn = false
                        notice = .healthIsOff
                    }
                }
            } else {
                model.healthOn = false
            }
        }
    }
}
