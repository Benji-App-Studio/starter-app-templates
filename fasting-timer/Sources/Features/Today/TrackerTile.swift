import SwiftUI

/// One tracker on Today: a progress ring with the symbol inside, the name and the value under it.
/// Four sit in a row in one card; at accessibility sizes they stack.
struct TrackerTile: View {
    let title: String
    let symbol: String
    let tint: Color
    let value: String
    let goal: String
    let progress: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ZStack {
                    Circle().fill(tint.opacity(0.12))
                    Circle().stroke(Theme.track, lineWidth: Theme.Size.trackerStroke)
                    Circle()
                        .trim(from: 0, to: min(max(progress, 0), 1))
                        .stroke(tint, style: StrokeStyle(lineWidth: Theme.Size.trackerStroke, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Image(systemName: symbol)
                        .font(.system(size: Theme.Size.trackerGlyph, weight: .semibold))
                        .foregroundStyle(tint)
                }
                .frame(width: Theme.Size.trackerRing, height: Theme.Size.trackerRing)
                .animation(Motion.value, value: progress)
                VStack(spacing: 0) {
                    Text(title)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text(value)
                        .font(Theme.Typeface.caption.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.xs)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(value) \(goal)")
        .accessibilityAddTraits(.isButton)
    }
}
