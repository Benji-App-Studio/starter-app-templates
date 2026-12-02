import SwiftUI

/// A solid one-point divider in the hairline colour, visible on the night sky and on the pale dawn.
struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: Theme.Stroke.hairline)
            .accessibilityHidden(true)
    }
}
