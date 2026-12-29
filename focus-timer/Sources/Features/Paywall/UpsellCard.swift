import SwiftUI

/// The friendly Pro card that appears once at the start of a break.
struct UpsellCard: View {
    @Environment(RoomStore.self) private var room
    let onPro: () -> Void
    let onClose: () -> Void

    var body: some View {
        CardShell(title: PaywallConfig.upsellTitle) {
            PetView(skin: room.skin, pose: .mug, size: Theme.Size.pose * 0.6)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(PaywallConfig.benefits) { BenefitRow(benefit: $0) }
            }
            Button(PaywallConfig.upsellButton, action: onPro)
                .buttonStyle(.compact(.coral))
            Button("MAYBE LATER", action: onClose)
                .buttonStyle(.compact(.cream, height: Theme.Size.smallButton))
        }
    }
}
