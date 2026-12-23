import SwiftUI

/// One page on the Coach tab: an illustration and the one thing it gives you, straight on the
/// page's tint.
struct CoachCard: View {
    let art: String
    let detail: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Art(art, height: 150)
            Text(detail)
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}
