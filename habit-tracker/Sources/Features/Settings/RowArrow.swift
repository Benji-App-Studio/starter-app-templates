import SwiftUI

/// The quiet mark at the end of a Settings row that leaves the app or opens a sheet.
struct RowArrow: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.muted)
            .accessibilityHidden(true)
    }
}
