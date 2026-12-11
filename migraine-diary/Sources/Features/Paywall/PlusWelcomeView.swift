import SwiftUI

/// Shown once right after buying: what just unlocked, and the way back into the app.
struct PlusWelcomeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false

    var body: some View {
        StepScaffold {
            ArtPlate(name: "pose-star", height: Theme.Size.heroArt * 1.2, plate: Theme.warmSoft)
                .scaleEffect(appeared ? 1 : 0.96)
                .opacity(appeared ? 1 : 0)
            StepHeader(title: "Welcome to Hushday Plus",
                       subtitle: "Everything below is open now. Your diary keeps working the same way.")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(PaywallConfig.features) { feature in
                    Label {
                        Text(feature.title)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.positive)
                    }
                }
            }
            .card()
        } footer: {
            PrimaryButton(title: "Start exploring") { dismiss() }
        }
        .background(Theme.background.ignoresSafeArea())
        .motion(Motion.screen, value: appeared)
        .sensoryFeedback(.success, trigger: appeared) { _, new in new }
        .onAppear { appeared = true }
    }
}
