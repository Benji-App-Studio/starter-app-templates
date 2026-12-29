import SwiftUI

/// The peach-to-lilac sky (plum at night) with soft clouds drifting at the corners. Under Reduce
/// Motion the clouds hold still. `clouds: false` clears the sky for the focus screen.
struct SkyBackground: View {
    var clouds = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drifted = false

    var body: some View {
        LinearGradient(colors: [Theme.skyTop, Theme.skyBottom], startPoint: .top, endPoint: .bottom)
            .overlay {
                ZStack {
                    cloud.offset(x: -Theme.Size.cloud * 0.35 + drift, y: Theme.Spacing.section)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    cloud.offset(x: Theme.Size.cloud * 0.3 - drift, y: -Theme.Spacing.section)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    cloud.scaleEffect(0.7).offset(x: -Theme.Size.cloud * 0.4 + drift * 0.6, y: Theme.Spacing.xl)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                }
                .opacity(clouds ? 1 : 0)
            }
            .animation(reduceMotion ? nil : Motion.drift, value: drifted)
            .onAppear { drifted = !reduceMotion }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private var drift: CGFloat { drifted ? Motion.driftDistance : 0 }

    private var cloud: some View {
        Image(decorative: "ui-cloud")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.cloud)
            .opacity(0.9)
    }
}
