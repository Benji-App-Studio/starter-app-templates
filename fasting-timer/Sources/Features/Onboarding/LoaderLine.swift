import SwiftUI

struct LoaderLine: View {
    let title: String
    let progress: Double
    /// Set once the bar has finished filling, so the tick never shows ahead of the bar.
    let isDone: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Theme.success)
                    .opacity(isDone ? 1 : 0)
                    .animation(Motion.quick, value: isDone)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.accent).frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: Theme.Size.progressBar)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(isDone ? "Done" : "In progress")
    }
}
