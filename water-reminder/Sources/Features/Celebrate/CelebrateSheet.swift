import SwiftUI

/// Opened from the chip that appears when the goal is met: the day as a card to share.
struct CelebrateSheet: View {
    let critter: Critter
    let intake: DayIntake
    let unit: VolumeUnit
    let drinks: [Drink]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @State private var image: Image?

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            card
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            Text(critter.line)
                .font(Theme.Typeface.title3.weight(.regular))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.secondary)
            Spacer()
            if let image {
                ShareLink(item: image, preview: SharePreview("My day with \(AppConfig.name)", image: image)) {
                    Label("SHARE MY DAY", systemImage: "square.and.arrow.up")
                        .labelStyle(PillLabelStyle(showsIcon: true))
                        .font(Theme.Typeface.buttonLarge)
                        .foregroundStyle(Theme.onButton)
                        .padding(.horizontal, Theme.Spacing.xl)
                        .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section, minHeight: Theme.Size.pillButtonLarge)
                        .background(Theme.button, in: .capsule)
                }
                .buttonStyle(PressStyle())
            }
            TextAction(title: "DONE") { dismiss() }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.background)
        .task { render() }
    }

    private var card: some View {
        ShareCard(critter: critter, intake: intake, unit: unit, drinkCount: drinks.count)
    }

    private func render() {
        let renderer = ImageRenderer(content: card.environment(\.colorScheme, .light))
        renderer.scale = displayScale
        if let uiImage = renderer.uiImage { image = Image(uiImage: uiImage) }
    }
}
