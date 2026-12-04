import SwiftUI

/// Today's affirmation with a Share pill that opens the shareable card.
struct AffirmationCard: View {
    @State private var shares = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Daily Affirmation", symbol: "sun.max.fill", color: Theme.ink)
            Text(AffirmationConfig.today(.now))
                .font(Theme.Typeface.quote)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button { shares = true } label: {
                Label("Share", systemImage: "square.and.arrow.up")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.Tint.sunInk)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget - 6)
                    .background(Theme.Tint.sun, in: .capsule)
            }
            .buttonStyle(PressStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .sheet(isPresented: $shares) {
            AffirmationShareSheet(text: AffirmationConfig.today(.now))
                .presentationDetents([.large])
        }
    }
}
