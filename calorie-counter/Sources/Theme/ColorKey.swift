import SwiftUI

/// The small printed square that keys a macro to its ring color. The words beside it carry the meaning.
struct ColorKey: View {
    let color: Color

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: Theme.Size.colorKey, height: Theme.Size.colorKey)
            .accessibilityHidden(true)
    }
}
