import SwiftUI

struct CheckInSummary: View {
    let emotion: CheckInEmotion?
    let details: [String]
    let because: String
    let confidence: Confidence?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                (emotion?.art ?? .emotionCalm).image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.face, height: Theme.Size.face)
                    .opacity(emotion == nil ? Theme.Fade.locked : 1)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(emotion?.title ?? "Indifferent")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    if !details.isEmpty {
                        Text(details.joined(separator: ", "))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
            row("Because", because.isEmpty ? "Not said" : because)
            row("Confidence", confidence?.title ?? "Not answered")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title).font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
            Text(value).font(Theme.Typeface.label).foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
