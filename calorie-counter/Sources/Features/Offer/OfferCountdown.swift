import SwiftUI

/// Days, hours, minutes and seconds left on the offer, ticking once a second from the one stored
/// deadline, so this screen and the Journal card always agree.
struct OfferCountdown: View {
    let remaining: TimeInterval

    var body: some View {
        let total = Int(remaining.rounded(.up))
        HStack(alignment: .top, spacing: Theme.Spacing.xxs) {
            CountdownTile(value: total / 86_400, unit: "days")
            CountdownTile(value: total / 3_600 % 24, unit: "hr")
            CountdownTile(value: total / 60 % 60, unit: "min")
            CountdownTile(value: total % 60, unit: "sec")
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Offer ends in \(Duration.seconds(total).formatted(.units(allowed: [.minutes, .seconds], width: .wide)))")
    }
}
