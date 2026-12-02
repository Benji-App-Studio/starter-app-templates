import SwiftUI

/// Why a typed value cannot be used, printed under its field in the over color with a mark, so the
/// meaning never rests on color alone.
struct FieldError: View {
    let message: String

    var body: some View {
        Label {
            Text(message)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "exclamationmark.circle.fill")
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.over)
        .accessibilityHidden(true)
    }
}
