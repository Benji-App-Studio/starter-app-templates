import SwiftUI

/// A short line under a form field: what is missing or what went wrong, with a symbol so it does not
/// rely on colour alone.
struct FormMessage: View {
    let text: String
    let symbol: String
    var isError = false

    var body: some View {
        Label(text, systemImage: symbol)
            .labelStyle(ChipLabelStyle())
            .font(Theme.Typeface.caption)
            .foregroundStyle(isError ? Theme.danger : Theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
