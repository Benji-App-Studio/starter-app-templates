import SwiftUI

/// The hairline between two table rows.
struct TableDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: Theme.Line.hairline)
            .accessibilityHidden(true)
    }
}
