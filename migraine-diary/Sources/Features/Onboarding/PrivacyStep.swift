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
                BulletRow(symbol: "lock", text: "Records are kept only on this phone")
                BulletRow(symbol: "square.and.arrow.up", text: "Reports leave only when you share them")
                BulletRow(symbol: "trash", text: "Delete everything anytime in Profile")
            }
            .card()
            InfoNote(text: "\(AppConfig.name) is a personal diary, not a diagnosis or medical advice. Talk with a doctor about your health and your medicines.",
                     symbol: "stethoscope")
        } footer: {
            PrimaryButton(title: "Start my diary", action: onFinish)
        }
    }
}
