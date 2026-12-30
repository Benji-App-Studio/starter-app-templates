import SwiftUI

/// "Breathe and Unwind" on Home: one wide pastel card for the breathing exercise, with the clay orb
/// art on the right and a Start capsule.
struct BreatheCard: View {
    let start: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Breathe and Unwind", symbol: "wind", color: Theme.plum)
            Button(action: start) {
                HStack(alignment: .bottom, spacing: 0) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Mindful Breathing")
                            .font(Theme.Typeface.section)
                            .foregroundStyle(Theme.ink)
                        Text("Breathe your stress out")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.ink.opacity(0.75))
                        Spacer(minLength: Theme.Spacing.sm)
                        Text("Start")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.onPlum)
                            .padding(.horizontal, Theme.Spacing.xl)
                            .frame(minHeight: Theme.Size.tapTarget - 4)
                            .background(Theme.plum, in: .capsule)
                    }
                    .padding(Theme.Spacing.md)
                    Spacer(minLength: 0)
                    Image("art-breathe")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.breatheCard.width * 0.42)
                        .padding(.trailing, Theme.Spacing.sm)
                        .padding(.bottom, Theme.Spacing.md)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: Theme.Size.breatheCard.height, alignment: .leading)
                .background(
                    LinearGradient(colors: [Theme.plumTint, Theme.Tint.rose.opacity(0.8)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: .rect(cornerRadius: Theme.Radius.card)
                )
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .zoomSource(ActivitySheet.breatheCard)
            .accessibilityLabel("Mindful Breathing. Breathe your stress out")
            .accessibilityHint("Starts the breathing exercise")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
