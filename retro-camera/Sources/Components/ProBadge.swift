import SwiftUI

/// The small lock shown on Pro films and tools while not subscribed.
struct ProBadge: View {
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 20, height: 20)
            .background(Theme.pro, in: .circle)
            .accessibilityLabel("Pro")
    }
}
