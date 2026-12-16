import SwiftUI

/// The small tinted check beside each "Subscribe to keep" line.
struct TrialCheck: View {
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 20

    var body: some View {
        Image(systemName: "checkmark")
            .font(.caption2.weight(.bold))
            .foregroundStyle(Theme.apricot)
            .frame(width: size, height: size)
            .background(Theme.apricotSoft, in: .circle)
    }
}
