import SwiftUI

/// A quiet text action (Restore, Terms, Change) with at least a 44 pt hit area.
struct TextLink: View {
    let title: String
    var underlined = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .underline(underlined)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
        }
        .buttonStyle(RowPressStyle())
    }
}
