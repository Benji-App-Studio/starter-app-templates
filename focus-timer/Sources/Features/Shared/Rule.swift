import SwiftUI

/// A printed hairline between rows.
struct Rule: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: Theme.Stroke.hairline)
            .accessibilityHidden(true)
    }
}
