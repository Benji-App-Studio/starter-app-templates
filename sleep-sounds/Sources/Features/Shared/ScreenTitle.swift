import SwiftUI

/// The light, large title at the top of Saved, Nights and Settings. Light weight instead of the
/// system's bold large title, because thin strokes read as calm at night.
struct ScreenTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.display)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}
