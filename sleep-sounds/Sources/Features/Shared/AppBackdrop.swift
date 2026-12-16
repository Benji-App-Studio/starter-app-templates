import SwiftUI

/// The backdrop behind every tab: deep indigo at the top easing into violet at the bottom,
/// so the mini player and tab bar sit on the warmest part of the night.
struct AppBackdrop: View {
    var body: some View {
        LinearGradient(colors: [Theme.appTop, Theme.appBottom], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}
