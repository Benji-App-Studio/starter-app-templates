import SwiftUI

/// "What's waiting in your plan": the three kinds of training, each with its picture and a line.
struct WaitingSection: View {
    private let items: [(art: String, title: String, text: String)] = [
        ("artKegel", "Kegel", "Up to three short sessions a day. Holds grow from 3 to 8 seconds as you level up."),
        ("artFitness", "Core", "Five floor exercises for glutes, hips and core, the muscles that back up your pelvic floor."),
        ("artBreath", "Breathing", "Slow belly breathing with a long exhale to release tension and help the muscles relax."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("What's waiting in your plan")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(items, id: \.title) { item in
                    VStack(spacing: Theme.Spacing.xs) {
                        ArtPlate(name: item.art, height: Theme.Size.thumb * 1.4, radius: Theme.Radius.row)
                        Text(item.title)
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                }
            }
            .dynamicTypeSize(...Theme.illustrationTypeLimit)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(items, id: \.title) { item in
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(Theme.gold)
                            .accessibilityHidden(true)
                        Text("**\(item.title):** \(item.text)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .card(padding: Theme.Spacing.lg)
    }
}
