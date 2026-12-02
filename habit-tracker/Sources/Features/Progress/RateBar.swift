import SwiftUI

/// A habit's last 30 days as a thin bar toward every due day done.
struct RateBar: View {
    /// 0…1.
    let rate: Double

    var body: some View {
        Canvas { context, size in
            let track = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2)
            context.fill(track, with: .color(Theme.track))
            guard rate > 0 else { return }
            // Never thinner than a dot, so a low rate still shows.
            let width = max(size.height, size.width * min(rate, 1))
            let fill = Path(roundedRect: CGRect(x: 0, y: 0, width: width, height: size.height), cornerRadius: size.height / 2)
            context.fill(fill, with: .color(Theme.accent))
        }
        .frame(height: Theme.Size.rateBar)
        .accessibilityHidden(true)
    }
}
