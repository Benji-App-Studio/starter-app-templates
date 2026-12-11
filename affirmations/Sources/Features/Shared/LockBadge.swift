import SwiftUI

/// The small lock on a tile that needs Premium.
struct LockBadge: View {
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 24, height: 24)
            .background(.black.opacity(0.45), in: .circle)
            .accessibilityHidden(true)
    }
}
