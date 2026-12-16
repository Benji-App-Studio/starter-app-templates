import SwiftUI

/// The small grey caption that sits above a grey input field.
struct FieldLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
            .padding(.leading, Theme.Spacing.xxs)
    }
}
