import SwiftUI

/// The soft edge under the header: rows that scroll up sink into the page instead of being cut off.
struct PageEdge: View {
    var body: some View {
        LinearGradient(colors: [Theme.background, Theme.background.opacity(0)], startPoint: .top, endPoint: .bottom)
            .frame(height: Theme.Spacing.sm)
            .allowsHitTesting(false)
    }
}
