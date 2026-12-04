import SwiftUI

/// "YOUR REWARD": the one-time offer with its countdown, while it lasts.
struct RewardCard: View {
    let deadline: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Mascot(pose: .gift, size: Theme.Size.smallArt)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("YOUR REWARD").font(Theme.Typeface.badge).foregroundStyle(Theme.onApricot)
                    Text("Claim your discount").font(Theme.Typeface.headline).foregroundStyle(Theme.onApricot)
                    OfferCountdown(deadline: deadline, compact: true)
                        .foregroundStyle(Theme.onApricot)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Theme.onApricot)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.apricot, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
    }
}
