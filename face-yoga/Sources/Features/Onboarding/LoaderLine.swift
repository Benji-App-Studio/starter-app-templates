import SwiftUI

/// One labelled bar of the "Generating" page, with its percentage on the right.
struct LoaderLine: View {
    let title: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(Int(progress * 100))%")
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText(value: progress))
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
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}
