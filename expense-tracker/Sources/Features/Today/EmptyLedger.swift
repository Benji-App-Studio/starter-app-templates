import SwiftUI

/// Today before anything is logged: a blank receipt and one sentence. The pinned button below is
/// the action.
struct EmptyLedger: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            BlankReceipt()
                .frame(width: Theme.Size.illustration, height: Theme.Size.illustration)
            Text("Add what you spend as it happens. The number above drops with every entry.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, Theme.Spacing.xs)
    }
}
