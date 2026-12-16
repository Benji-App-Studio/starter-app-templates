import SwiftUI

extension View {
    /// Pads a block that sits inside a form group (timers, choice circles) so it reads as the open top
    /// of the sheet's white ledger rather than a row.
    func ledgerSection(vertical: CGFloat = Theme.Spacing.xl) -> some View {
        frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, vertical)
    }
}
