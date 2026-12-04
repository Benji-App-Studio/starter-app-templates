import SwiftUI

/// One tracker on Today: symbol, value against its goal and a thin progress line.
struct TrackerTile: View {
    let title: String
    let symbol: String
    let tint: Color
    let value: String
    let goal: String
    let progress: Double
    let action: () -> Void

    @ScaledMetric(relativeTo: .caption) private var width: CGFloat = 136

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Image(systemName: symbol).foregroundStyle(tint)
                    Text(title).font(Theme.Typeface.caption.weight(.semibold)).foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                Text(value)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .contentTransition(.numericText())
                Text(goal).font(Theme.Typeface.caption).foregroundStyle(Theme.muted).lineLimit(1)
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.track)
                        Capsule().fill(tint).frame(width: proxy.size.width * min(max(progress, 0), 1))
                    }
                }
                .frame(height: 4)
                .animation(Motion.value, value: progress)
            }
            .padding(Theme.Spacing.md)
            .frame(width: width, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(value) \(goal)")
    }
}
