import SwiftUI

struct ChallengeReview: View {
    let name: String
    let symbol: String
    let detail: String
    let why: String
    let firstStep: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label(name, systemImage: symbol)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.coralInk)
            row("Goal", detail)
            row("Why it matters", why)
            row("First step", firstStep)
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
