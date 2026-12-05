import SwiftUI

/// One short bar per move; done bars are filled and the current one fills as the move runs.
struct SegmentBar: View {
    let count: Int
    let index: Int
    let progress: Double

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<count, id: \.self) { item in
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.ink.opacity(0.15))
                        Capsule().fill(Theme.ink)
                            .frame(width: proxy.size.width * (item < index ? 1 : item == index ? progress : 0))
                    }
                }
                .frame(height: 4)
            }
        }
        .animation(.linear(duration: 1), value: progress)
        .accessibilityElement()
        .accessibilityLabel("Exercise \(index + 1) of \(count)")
    }
}
