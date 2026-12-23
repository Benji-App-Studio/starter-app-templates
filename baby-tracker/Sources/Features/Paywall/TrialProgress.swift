import SwiftUI

/// The trial as one bar: the part used fills in apricot from the left.
struct TrialProgress: View {
    let daysLeft: Int
    @State private var filled = false
    @ScaledMetric(relativeTo: .caption) private var height: CGFloat = 8

    private var used: Double {
        Double(TrialConfig.days - daysLeft) / Double(max(TrialConfig.days, 1))
    }

    var body: some View {
        Capsule()
            .fill(Theme.raised)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(Theme.apricot)
                        .frame(width: filled ? max(height, proxy.size.width * used) : 0)
                        .opacity(used > 0 ? 1 : 0)
                }
            }
            .frame(height: height)
            .clipShape(.capsule)
            .accessibilityElement()
            .accessibilityLabel("\(daysLeft) of \(TrialConfig.days) trial days left")
            .onAppear { withAnimation(Motion.fill) { filled = true } }
    }
}
