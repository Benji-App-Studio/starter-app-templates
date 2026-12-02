import SwiftUI

/// The title at the top of Saved, Nights and Settings: SF Pro expanded at a display size, light.
/// The wide letters give the screens the room's slow, open voice instead of the system's bold title.
struct ScreenTitle: View {
    let title: String

    @ScaledMetric(relativeTo: .largeTitle) private var size = Theme.Size.masthead

    var body: some View {
        Text(title)
            .font(Theme.Typeface.masthead(size))
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}
