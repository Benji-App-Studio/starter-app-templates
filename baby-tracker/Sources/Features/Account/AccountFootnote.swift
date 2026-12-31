import SwiftUI

/// Small explanatory text under a group of rows.
struct AccountFootnote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.xxs)
            .padding(.top, Theme.Spacing.sm)
    }
}
