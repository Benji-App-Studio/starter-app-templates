import SwiftUI

/// Today's affirmation on a soft sky card with a faint quotation mark behind it, and a white
/// Share capsule that opens the shareable card.
struct AffirmationCard: View {
    @Environment(AppModel.self) private var model
    @State private var shares = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Daily Affirmation", symbol: "lightbulb.max.fill", color: Theme.plum)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(AffirmationConfig.today(model.today))
                    .font(.system(.title3, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button { shares = true } label: {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text("Share")
                        Image(systemName: "chevron.right")
                            .font(.system(.caption, weight: .bold))
                    }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.pill + 2)
                    .background(Theme.card, in: .capsule)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .topTrailing) {
                Image(systemName: "quote.closing")
                    .font(.system(size: 120, weight: .black))
                    .foregroundStyle(Theme.Tint.skyInk.opacity(0.08))
                    .offset(x: -Theme.Spacing.md, y: -Theme.Spacing.xs)
                    .accessibilityHidden(true)
            }
            .background(Theme.Tint.sky, in: .rect(cornerRadius: Theme.Radius.card))
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .sheet(isPresented: $shares) {
            AffirmationShareSheet(text: AffirmationConfig.today(model.today))
                .presentationDetents([.large])
        }
    }
}
