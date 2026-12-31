import SwiftUI

/// A large serif section title sitting on the background above a group of rows ("Children", "Share & rate").
struct AccountSectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.cardTitle)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.xxs)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.sm)
            .accessibilityAddTraits(.isHeader)
    }
}
