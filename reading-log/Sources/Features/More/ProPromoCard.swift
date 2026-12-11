import SwiftUI

/// The PRO card shown to free readers on More and in the Store.
struct ProPromoCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            Mascot(pose: .gift, size: Theme.Size.smallArt - Theme.Spacing.md)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("\(AppConfig.name) PRO")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.onGold)
                Text("Unlimited books, all-time stats, book summaries and every look.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onGold)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    model.presentPaywall()
                } label: {
                    Text("Go Pro")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onNight)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.night, in: .capsule)
                }
                .buttonStyle(PrimaryPressStyle())
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.gold, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
