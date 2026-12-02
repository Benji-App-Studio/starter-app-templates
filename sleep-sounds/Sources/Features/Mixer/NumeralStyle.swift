import SwiftUI

extension View {
    /// The big ultralight figures: ink, one line, shrinking rather than wrapping at large text sizes.
    func numeralStyle() -> some View {
        foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}
