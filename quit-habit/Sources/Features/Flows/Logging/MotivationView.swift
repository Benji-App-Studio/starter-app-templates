import SwiftUI

/// "I get motivated": today's affirmation on a card you can share, and your own reason.
struct MotivationView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router

    var body: some View {
        FlowPage(title: "My daily affirmation", accent: Theme.sunInk, leading: .close, onLeading: router.close, buttonTitle: "Done", onContinue: router.finish) {
            VStack(spacing: Theme.Spacing.lg) {
                Art.affirmDunes.image
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .accessibilityHidden(true)
                Text(Affirmations.today())
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                SharePictureButton(card: ShareCard(art: .nimbusHeart, title: Affirmations.today(), text: ""), showsTitle: true)
            }
            .card()
            if let reason = model.profile.reason {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("My compass")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.secondary)
                    Label(reason.title, systemImage: reason.symbol)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    if !model.profile.affirmation.isEmpty {
                        Text(model.profile.affirmation)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(tint: Theme.mint.opacity(0.14))
            }
        }
    }
}
