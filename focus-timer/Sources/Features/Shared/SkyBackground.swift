import SwiftUI

/// The peach-to-lilac sky (plum at night) with soft clouds drifting at the corners.
struct SkyBackground: View {
    var clouds = true

    var body: some View {
        LinearGradient(colors: [Theme.skyTop, Theme.skyBottom], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .topLeading) {
                if clouds { cloud.offset(x: -Theme.Size.cloud * 0.35, y: Theme.Spacing.section) }
            }
            .overlay(alignment: .bottomTrailing) {
                if clouds { cloud.offset(x: Theme.Size.cloud * 0.3, y: -Theme.Spacing.section) }
            }
            .overlay(alignment: .bottomLeading) {
                if clouds { cloud.scaleEffect(0.7).offset(x: -Theme.Size.cloud * 0.4, y: Theme.Spacing.xl) }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private var cloud: some View {
        Image(decorative: "ui-cloud")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.cloud)
            .opacity(0.9)
    }
}
