import SwiftUI

struct MacroPill: View {
    let title: String
    let grams: Double
    let color: Color

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text("\(Int(grams.rounded())) g")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xs)
        .background(color.opacity(0.15), in: .rect(cornerRadius: Theme.Radius.small))
        .accessibilityElement(children: .combine)
    }
}
