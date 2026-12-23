import SwiftUI

/// One line of the "Creating a program" loader: what is being done, its percentage counting up on
/// the right (a tick once it is done), and a thin bar under it.
struct LoaderLine: View {
    let title: String
    let progress: Double
    /// Set once the bar has finished filling, so the tick never shows ahead of the bar.
    let isDone: Bool

    private var percent: Int { Int((progress * 100).rounded()) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(progress > 0 ? Theme.ink : Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                Spacer(minLength: Theme.Spacing.xs)
                ZStack(alignment: .trailing) {
                    Text("\(percent)%")
                        .font(Theme.Typeface.caption.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText(value: Double(percent)))
                        .opacity(isDone ? 0 : 1)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.body)
                        .foregroundStyle(Theme.mint)
                        .opacity(isDone ? 1 : 0)
                }
                .animation(Motion.quick, value: isDone)
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.mint).frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: Theme.Size.loaderBar)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(isDone ? "Done" : "\(percent) percent")
    }
}
