import SwiftUI

/// The privacy promise and the one medical line: a diary, not a diagnosis.
struct PrivacyStep: View {
    let onFinish: () -> Void

    var body: some View {
        StepScaffold {
            ArtPlate(name: "pose-privacy", height: Theme.Size.heroArt)
            StepHeader(title: "Your diary stays on this iPhone",
                       subtitle: "No account, no cloud, nothing uploaded. You decide when to share a report.")
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                row("lock", "Records are kept only on this phone")
                row("square.and.arrow.up", "Reports leave only when you share them")
                row("trash", "Delete everything anytime in Profile")
            }
            .card()
            InfoNote(text: "\(AppConfig.name) is a personal diary, not a diagnosis or medical advice. Talk with a doctor about your health and your medicines.",
                     symbol: "stethoscope")
        } footer: {
            PrimaryButton(title: "Start my diary", action: onFinish)
        }
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Theme.accent)
        }
    }
}
