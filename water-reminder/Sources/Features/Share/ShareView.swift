import SwiftUI

/// Shows the picture of a full day and hands it to the share sheet.
struct ShareView: View {
    let intake: DayIntake
    @Environment(HydrationSettings.self) private var settings
    @Environment(DayClock.self) private var clock
    @Environment(Rewards.self) private var rewards
    @Environment(\.colorScheme) private var scheme
    @State private var picture: Image?

    private var card: some View {
        ShareCard(critter: rewards.activeCritter, amount: Volume.amount(intake.hydrationMl, in: settings.unit),
                  date: clock.now.formatted(.dateTime.day().month(.wide)))
    }

    var body: some View {
        SheetPage(title: "Share your day") {
            card
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .frame(maxWidth: .infinity)
                .accessibilityElement()
                .accessibilityLabel("\(rewards.activeCritter.name) on a full glass")
        } foot: {
            if let picture {
                ShareLink(item: picture, preview: SharePreview("A full glass", image: picture)) {
                    Text("Share")
                        .font(Theme.Typeface.button)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
                        .background(Theme.accent, in: .capsule)
                }
                .buttonStyle(SinkStyle())
            }
        }
        .onAppear {
            let renderer = ImageRenderer(content: card.environment(\.colorScheme, scheme))
            renderer.scale = 4
            picture = renderer.uiImage.map { Image(uiImage: $0) }
        }
    }
}
