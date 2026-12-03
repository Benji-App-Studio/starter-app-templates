import SwiftUI

/// The decorated header over every report: the app name between a sun and a moon on a pink wash.
struct ReportBanner: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image("mood-great").resizable().scaledToFit()
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            Text(AppConfig.name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Image("dot-sleepy").resizable().scaledToFit()
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.wash, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay(alignment: .topTrailing) {
            Image("sparkle").resizable().frame(width: Theme.Spacing.lg, height: Theme.Spacing.lg)
                .padding(Theme.Spacing.sm)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(AppConfig.name) report")
    }
}
