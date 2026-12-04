import SwiftUI

struct LoaderLine: View {
    let title: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Theme.success)
                    .opacity(progress >= 1 ? 1 : 0)
                    .animation(Motion.quick, value: progress >= 1)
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
        .accessibilityValue(progress >= 1 ? "Done" : "In progress")
    }
}
