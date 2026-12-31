import SwiftUI

/// The small crown on what needs a subscription.
struct ProCrown: View {
    var body: some View {
        Image(systemName: "crown.fill")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.onSun)
            .frame(width: Theme.Size.crown, height: Theme.Size.crown)
            .background(Theme.sun, in: .circle)
            .accessibilityHidden(true)
    }
}
