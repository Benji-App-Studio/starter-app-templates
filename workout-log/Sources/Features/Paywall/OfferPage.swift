import SwiftUI

/// Page one: the free-days headline over the body map and a rank card with the user's own name.
/// Without a trial on any plan the headline drops the number.
struct OfferPage: View {
    let trialDays: Int?
    let name: String
    let avatarAsset: String

    private var headline: Text {
        guard let trialDays else { return Text(PaywallConfig.offerNoTrial) }
        let highlight = Text(PaywallConfig.offerHighlight(trialDays: trialDays)).foregroundStyle(Theme.select)
        return Text("\(PaywallConfig.offerLead) \(highlight) \(PaywallConfig.offerTail)")
    }

    var body: some View {
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.xl, from: 0) {
                headline
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                BodyMap { group in group == .legs ? Theme.bodyBase : Theme.accent }
                RankPreviewCard(name: name, avatarAsset: avatarAsset)
            }
        }
    }
}
