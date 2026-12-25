import SwiftUI

/// "Sync with Apple Health" on a class page, until saving is turned on. Asks for write access only.
struct HealthCard: View {
    let onFailure: (Notice) -> Void
    @Environment(AppModel.self) private var model
    @State private var health = HealthWriter()
    @State private var isAsking = false

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "heart.text.square.fill")
                .font(.title2)
                .foregroundStyle(Color(light: 0xE0245E, dark: 0xFF4F7E))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Sync with Apple Health")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Save finished classes as flexibility workouts. \(AppConfig.name) reads nothing from Health.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button { connect() } label: {
                    Text(isAsking ? "Connecting…" : "Connect")
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                    .disabled(isAsking)
            }
        }
        .card()
    }

    private func connect() {
        isAsking = true
        Task {
            if await health.requestAccess() {
                model.healthOn = true
            } else {
                onFailure(Notice(title: "Apple Health is off",
                                 message: "Allow \(AppConfig.name) to save workouts in the Health app, under Sharing, then try again."))
            }
            isAsking = false
        }
    }
}
