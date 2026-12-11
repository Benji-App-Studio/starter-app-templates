import SwiftUI

/// Step 13: optional Apple Health saving. Off by default; iOS asks for permission only when the
/// switch is turned on.
struct HealthStep: View {
    @Environment(AppModel.self) private var model
    @State private var isOn = false
    @State private var health = HealthWriter()

    var body: some View {
        StepScroll {
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 72))
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)
                .accessibilityHidden(true)
            StepTitle(title: "Save workouts to Apple Health?", subtitle: "Each finished workout is added to Health with its length and an estimate of active energy. Rally reads nothing from Health. You can change this in Settings.")
            if HealthWriter.isAvailable {
                Toggle(isOn: $isOn) {
                    Text("Save to Apple Health")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                }
                .card()
            } else {
                Text("Apple Health is not available on this device.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .onAppear { isOn = model.healthOn }
        .onChange(of: isOn) { _, wantsOn in
            guard wantsOn != model.healthOn else { return }
            if wantsOn {
                Task {
                    let allowed = await health.requestAccess()
                    model.healthOn = allowed
                    if !allowed { isOn = false }
                }
            } else {
                model.healthOn = false
            }
        }
    }
}
