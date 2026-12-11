import SwiftUI

/// Names with a bar for how often each came up, longest first unless the order matters (weekdays).
struct RankedBars: View {
    let items: [CountedItem]
    let color: Color
    var sorted = true
    let empty: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    private var maximum: Int { max(items.map(\.count).max() ?? 1, 1) }

    var body: some View {
        if items.isEmpty || items.allSatisfy({ $0.count == 0 }) && !empty.isEmpty {
            Text(empty)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack {
                            Label(item.name, systemImage: item.symbol)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                                .labelStyle(.titleOnly)
                            Spacer()
                            Text("\(item.count)")
                                .font(Theme.Typeface.callout.monospacedDigit())
                                .foregroundStyle(Theme.muted)
                        }
                        GeometryReader { proxy in
                            Capsule()
                                .fill(Theme.track)
                                .overlay(alignment: .leading) {
                                    Capsule()
                                        .fill(color)
                                        .frame(width: proxy.size.width * (drawn ? CGFloat(item.count) / CGFloat(maximum) : 0))
                                }
                        }
                        .frame(height: Theme.Size.dot)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(item.name), \(item.count)")
                }
            }
            .onAppear {
                guard !reduceMotion else {
                    drawn = true
                    return
                }
                withAnimation(Motion.draw.delay(Motion.drawDelay)) { drawn = true }
            }
        }
    }
}
