import SwiftUI

/// One paged card on the Coach tab.
struct CoachCard: View {
    let art: String
    let title: String
    let detail: String
    let tint: Color

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Art(art, height: 140)
            Text(title)
                .font(Theme.Typeface.displaySmall)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(detail)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(tint, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
